import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../../categories/domain/repositories/category_repository.dart';
import '../../../../tenders/domain/entities/tender_category.dart';
import '../../../domain/entities/payment.dart';
import '../../../domain/entities/plan_terms.dart';
import '../../../domain/entities/price_seen.dart';
import '../../../domain/entities/subscription_plan.dart';
import '../../../domain/repositories/subscription_repository.dart';
import '../../payment_args.dart';

part 'payment_event.dart';
part 'payment_state.dart';

/// Ödəniş: sifariş → bankın səhifəsi → serverdə yoxlama.
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc(
    this._subscriptions,
    this._categories,
    PaymentArgs args, {
    this.checkInterval = const Duration(seconds: 2),
  }) : super(PaymentState(planCode: args.plan, period: args.period)) {
    on<PaymentStarted>(_onStarted, transformer: restartable());
    on<_PaymentCategoriesChanged>(_onCategoriesChanged, transformer: restartable());
    on<PaymentMethodChanged>((e, emit) => emit(state.copyWith(method: e.method)));
    on<PaymentSubmitted>(_onSubmitted, transformer: droppable());
    on<PaymentCheckoutClosed>(_onCheckoutClosed, transformer: droppable());
    _changes = _categories.changes.listen((_) => add(const _PaymentCategoriesChanged()));
    // Ödəniş addımı açıldı: cavabı gözlənilmir.
    _subscriptions.track(PriceSeen.payment(args.plan, args.period));
  }

  /// Bank "uğurlu" qaytarandan sonra serverin təsdiqi bir neçə saniyə gecikə bilər.
  static const _checksAfterSuccess = 5;

  final SubscriptionRepository _subscriptions;
  final CategoryRepository _categories;
  final Duration checkInterval;
  late final StreamSubscription<void> _changes;

  static List<CategoryCode> _ordered(Set<CategoryCode> codes) => CategoryCode.values.where(codes.contains).toList();

  Future<void> _onStarted(PaymentStarted event, Emitter<PaymentState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (plans, watched, terms) =
        await (_subscriptions.getPlans(), _categories.getWatched(), _subscriptions.getTerms()).wait;
    final plan = plans.valueOrNull?.where((p) => p.code == state.planCode).firstOrNull;
    final failure = plans.failureOrNull ?? watched.failureOrNull;
    if (plan == null || failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure ?? const Failure(FailureCode.notFound)));
      return;
    }
    emit(state.copyWith(
      status: LoadStatus.success,
      plan: plan,
      watched: _ordered(watched.valueOrNull!.codes),
      // Oxunmasa, bitmə tarixi bugündən sayılır.
      kept: terms.valueOrNull?.kept(state.planCode, state.period),
    ));
  }

  Future<void> _onCategoriesChanged(_PaymentCategoriesChanged event, Emitter<PaymentState> emit) async {
    final watched = await _categories.getWatched();
    if (watched.valueOrNull case final value?) emit(state.copyWith(watched: _ordered(value.codes)));
  }

  Future<void> _onSubmitted(PaymentSubmitted event, Emitter<PaymentState> emit) async {
    if (state.plan == null || state.needsCategories || state.submitStatus.isSubmitting) return;
    emit(state.copyWith(submitStatus: FormStatus.submitting));
    final result = await _subscriptions.createOrder(
      PaymentRequest(plan: state.planCode, period: state.period, method: state.method),
    );
    switch (result) {
      case Ok(:final value):
        // Düymə bankın səhifəsi bağlanıb nəticə yoxlanana qədər "yüklənir" qalır.
        emit(state.copyWith(order: Notice(value)));
      case Err(:final failure):
        emit(state.copyWith(submitStatus: FormStatus.failure, actionFailure: Notice(failure)));
    }
  }

  Future<void> _onCheckoutClosed(PaymentCheckoutClosed event, Emitter<PaymentState> emit) async {
    final orderId = state.order?.value.orderId;
    if (orderId == null) return;

    final checks = event.result == CheckoutResult.success ? _checksAfterSuccess : 1;
    Failure? failure;
    for (var i = 0; i < checks; i++) {
      if (i > 0) await Future<void>.delayed(checkInterval);
      switch (await _subscriptions.checkOrder(orderId)) {
        case Ok(value: PaymentStatus.completed):
          emit(state.copyWith(submitStatus: FormStatus.success, outcome: PaymentOutcome.paid));
          return;
        case Ok(value: PaymentStatus.failed):
          emit(state.copyWith(
            submitStatus: FormStatus.failure,
            actionFailure: Notice(const Failure(FailureCode.paymentDeclined)),
          ));
          return;
        case Ok(value: PaymentStatus.pending):
          failure = null;
        case Err(failure: final error):
          failure = error;
      }
    }

    switch (event.result) {
      case CheckoutResult.success || CheckoutResult.pending:
        emit(state.copyWith(submitStatus: FormStatus.success, outcome: PaymentOutcome.pending));
      case CheckoutResult.failed:
        emit(state.copyWith(
          submitStatus: FormStatus.failure,
          actionFailure: Notice(failure ?? const Failure(FailureCode.paymentDeclined)),
        ));
      case CheckoutResult.dismissed:
        // İstifadəçi özü bağlayıb: başqa üsulla yenidən cəhd edə bilər.
        emit(state.copyWith(submitStatus: FormStatus.initial));
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
