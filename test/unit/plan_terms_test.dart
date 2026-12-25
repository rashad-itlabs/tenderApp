import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/core/network/api_error.dart';
import 'package:tender/core/network/auth_interceptor.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/features/account/data/account_api.dart';
import 'package:tender/features/account/data/account_model.dart';
import 'package:tender/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:tender/features/subscription/data/services/remote_subscription_service.dart';
import 'package:tender/features/subscription/domain/entities/plan_terms.dart';
import 'package:tender/features/subscription/domain/entities/price_seen.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';

/// `GET /api/mobile/account` pulsuz günlərdə (docs/MOBILE-API.md, bölmə 3 və "Paying for a plan").
Map<String, dynamic> _account({Object? daysKept, Object? daysKeptPaid, bool teamMember = false, bool trial = true}) => {
      'ok': true,
      'user': {'id': 7, 'full_name': 'Aysel Quliyeva', 'email': 'aysel@example.test'},
      'subscription': {
        'plan_name': 'Sınaq (Korporativ)',
        'price': 0,
        'status': 'active',
        'start_date': '2026-12-20 14:00:00',
        'end_date': '2026-12-27 14:00:00',
        'trial': trial,
      },
      'plan': {'key': 'enterprise', 'cycle': 'monthly', 'max_categories': null},
      'plans': {
        'starter': {'monthly_price': 99, 'yearly_price': 999, 'max_categories': 1},
        'pro': {'monthly_price': 149, 'yearly_price': 1499, 'max_categories': 3},
        'enterprise': {'monthly_price': 299, 'yearly_price': 2999},
      },
      'categories': <String>[],
      'payments': <Object>[],
      'days_kept': daysKept,
      'days_kept_paid': daysKeptPaid,
      'team_member': teamMember,
    };

class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _arrived = StreamController<RequestOptions>.broadcast();
  int status = 204;

  /// Növbəti sorğu: gözləmə müddəti sabit deyil, maşın yüklü olanda da gəlir.
  Future<RequestOptions> get next => _arrived.stream.first.timeout(const Duration(seconds: 5));

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(options);
    _arrived.add(options);
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pulsuz günlər: subscription.trial oxunur', () {
    final account = AccountModel.fromJson(_account());
    final sub = account.subscription!.toEntity();
    expect(sub.isTrial, isTrue);
    expect(sub.plan.code, PlanCode.enterprise);
    expect(AccountModel.fromJson(_account(trial: false)).subscription!.toEntity().isTrial, isFalse);
  });

  test('days_kept: pulsuz günlərdə ödənilən paketin sonu dövrə görə (Bakı vaxtı)', () {
    final terms = AccountModel.fromJson(_account(daysKept: {
      'monthly': '26.01.2027 14:00',
      'yearly': '27.12.2027 14:00',
    })).terms;
    expect(terms.teamMember, isFalse);
    final monthly = terms.kept(PlanCode.starter, BillingPeriod.monthly)!;
    expect(monthly.how, KeptHow.free);
    expect(monthly.end, DateTime.utc(2027, 1, 26, 10).toLocal());
    expect(terms.kept(PlanCode.pro, BillingPeriod.yearly)!.end, DateTime.utc(2027, 12, 27, 10).toLocal());
  });

  test('days_kept_paid: eyni paket və başqa paket', () {
    final terms = AccountModel.fromJson(_account(trial: false, daysKeptPaid: {
      'starter': {
        'monthly': {'how': 'same', 'end': '20.02.2027 14:00', 'from': 'starter', 'left': 15},
      },
      'pro': {
        'monthly': {'how': 'money', 'end': '20.02.2027 14:00', 'from': 'starter', 'left': 15, 'days': 10},
      },
    })).terms;
    expect(terms.kept(PlanCode.starter, BillingPeriod.monthly)?.how, KeptHow.same);
    final money = terms.kept(PlanCode.pro, BillingPeriod.monthly)!;
    expect((money.how, money.from, money.left, money.days), (KeptHow.money, PlanCode.starter, 15, 10));
    // Bu dövr üçün heç nə saxlanmır.
    expect(terms.kept(PlanCode.pro, BillingPeriod.yearly), isNull);
    expect(terms.kept(PlanCode.enterprise, BillingPeriod.monthly), isNull);
  });

  test('null, köhnə server və ya oxunmayan tarix: saxlanan gün yoxdur', () {
    expect(AccountModel.fromJson(_account()).terms, const PlanTerms());
    final old = _account()..remove('days_kept')..remove('days_kept_paid')..remove('team_member');
    expect(AccountModel.fromJson(old).terms, const PlanTerms());
    expect(AccountModel.fromJson(_account(daysKept: {'monthly': 'sabah'})).terms.free, isEmpty);
  });

  test('komanda üzvü', () {
    expect(AccountModel.fromJson(_account(teamMember: true)).terms.teamMember, isTrue);
  });

  test('komanda üzvünün ödənişinə 403: "paket lazımdır" yox, serverin mətni', () {
    final e = ApiError.fromResponse(403, {'success': false, 'team_member': true, 'message': 'Paketi komandanın rəhbəri idarə edir.'});
    expect(e.code, FailureCode.rejected);
    expect(e.message, 'Paketi komandanın rəhbəri idarə edir.');
  });

  group('POST /api/pricing-event', () {
    late _Server server;
    late SubscriptionRepositoryImpl repo;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      server = _Server();
      final api = ApiClient(
        Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = server
          ..interceptors.add(AuthInterceptor(TokenStore())),
      );
      repo = SubscriptionRepositoryImpl(RemoteSubscriptionService(api, AccountApi(api)));
    });

    Future<Object?> sent(PriceSeen event) async {
      final next = server.next;
      repo.track(event);
      final request = await next;
      expect(request.path, '/api/pricing-event');
      expect(request.method, 'POST');
      return request.data;
    }

    test('pricing_view və pay_open, place: app', () async {
      expect(await sent(const PriceSeen.plans()), {'event': 'pricing_view', 'place': 'app'});
      expect(
        await sent(const PriceSeen.payment(PlanCode.pro, BillingPeriod.yearly)),
        {'event': 'pay_open', 'place': 'app', 'plan': 'pro', 'cycle': 'yearly'},
      );
    });

    test('boş 204 və ya xəta istifadəçiyə çıxmır, təkrar göndərilmir', () async {
      for (final status in [204, 429, 500]) {
        server.status = status;
        await sent(const PriceSeen.plans());
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(server.requests, hasLength(3));
    });
  });
}
