import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/utils/field_error.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../categories/domain/repositories/category_repository.dart';
import '../../../../tenders/domain/entities/tender_category.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/entities/subscription_plan.dart';
import '../../../domain/repositories/subscription_repository.dart';
import '../../payment_args.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc(this._subscriptions, this._categories, PaymentArgs args)
      : super(PaymentState(planCode: args.plan, period: args.period)) {
    on<PaymentStarted>(_onStarted, transformer: restartable());
    on<PaymentMethodChanged>((e, emit) => emit(state.copyWith(method: e.method)));
    on<PaymentCardNumberChanged>((e, emit) => emit(state.copyWith(cardNumber: _digits(e.value))));
    on<PaymentExpiryChanged>((e, emit) => emit(state.copyWith(expiry: e.value)));
    on<PaymentCvvChanged>((e, emit) => emit(state.copyWith(cvv: _digits(e.value))));
    on<PaymentSubmitted>(_onSubmitted, transformer: droppable());
  }

  final SubscriptionRepository _subscriptions;
  final CategoryRepository _categories;

  static String _digits(String v) => v.replaceAll(RegExp(r'\D'), '');

  Future<void> _onStarted(PaymentStarted event, Emitter<PaymentState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (plans, watched) = await (_subscriptions.getPlans(), _categories.getWatched()).wait;
    final plan = plans.valueOrNull?.where((p) => p.code == state.planCode).firstOrNull;
    if (plan == null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: plans.failureOrNull ?? const Failure(FailureCode.notFound)));
      return;
    }
    final codes = watched.valueOrNull ?? const {};
    emit(state.copyWith(
      status: LoadStatus.success,
      plan: plan,
      watched: CategoryCode.values.where(codes.contains).toList(),
    ));
  }

  Future<void> _onSubmitted(PaymentSubmitted event, Emitter<PaymentState> emit) async {
    final plan = state.plan;
    if (plan == null) return;
    if (state.method == PaymentMethod.card) {
      emit(state.copyWith(showErrors: true));
      if (!state.isCardValid) return;
    }

    emit(state.copyWith(submitStatus: FormStatus.submitting));
    final request = PaymentRequest(
      plan: plan.code,
      period: state.period,
      method: state.method,
      card: state.method == PaymentMethod.card
          ? CardDetails(number: state.cardNumber, expiry: state.expiry, cvv: state.cvv)
          : null,
    );
    final Result<Object?> result = state.method == PaymentMethod.card
        ? await _subscriptions.pay(request)
        : await _subscriptions.requestInvoice(request);

    switch (result) {
      case Ok():
        emit(state.copyWith(
          submitStatus: FormStatus.success,
          outcome: state.method == PaymentMethod.card ? PaymentOutcome.paid : PaymentOutcome.invoiceSent,
        ));
      case Err(:final failure):
        emit(state.copyWith(submitStatus: FormStatus.failure, actionFailure: Notice(failure)));
    }
  }
}
