part of 'payment_bloc.dart';

/// Bankın səhifəsi necə bağlandı.
enum CheckoutResult { success, pending, failed, dismissed }

enum PaymentOutcome {
  /// Paket aktivdir.
  paid,

  /// Bank və ya server ödənişi hələ təsdiqləməyib.
  pending,
}

final class PaymentState extends Equatable {
  const PaymentState({
    required this.planCode,
    required this.period,
    this.status = LoadStatus.initial,
    this.plan,
    this.kept,
    this.watched = const [],
    this.method = PaymentMethod.bankCard,
    this.submitStatus = FormStatus.initial,
    this.order,
    this.failure,
    this.actionFailure,
    this.outcome,
  });

  final PlanCode planCode;
  final BillingPeriod period;
  final LoadStatus status;
  final SubscriptionPlan? plan;

  /// İndi ödənilsə, qalan günlər necə saxlanır; `null` — saxlanan gün yoxdur.
  final KeptDays? kept;
  final List<CategoryCode> watched;
  final PaymentMethod method;
  final FormStatus submitStatus;

  /// Səhifə bunu dinləyib bankın səhifəsini açır.
  final Notice<PaymentOrder>? order;
  final Failure? failure;
  final Notice<Failure>? actionFailure;
  final PaymentOutcome? outcome;

  double get amount => plan?.price(period) ?? 0;

  /// Server kateqoriyasız sifariş qəbul etmir.
  bool get needsCategories => watched.isEmpty;

  /// Paket nə vaxta qədər açıq olacaq: qalan günlərlə serverin dediyi, yoxsa bu gündən [period].
  DateTime endsAt(DateTime now) => kept?.end ?? now.add(period.length);

  PaymentState copyWith({
    LoadStatus? status,
    SubscriptionPlan? plan,
    KeptDays? kept,
    List<CategoryCode>? watched,
    PaymentMethod? method,
    FormStatus? submitStatus,
    Notice<PaymentOrder>? order,
    Failure? failure,
    Notice<Failure>? actionFailure,
    PaymentOutcome? outcome,
  }) {
    return PaymentState(
      planCode: planCode,
      period: period,
      status: status ?? this.status,
      plan: plan ?? this.plan,
      kept: kept ?? this.kept,
      watched: watched ?? this.watched,
      method: method ?? this.method,
      submitStatus: submitStatus ?? this.submitStatus,
      order: order ?? this.order,
      failure: failure ?? this.failure,
      actionFailure: actionFailure ?? this.actionFailure,
      outcome: outcome ?? this.outcome,
    );
  }

  @override
  List<Object?> get props =>
      [planCode, period, status, plan, kept, watched, method, submitStatus, order, failure, actionFailure, outcome];
}
