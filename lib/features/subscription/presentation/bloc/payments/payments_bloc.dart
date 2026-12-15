import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/payment.dart';
import '../../../domain/repositories/subscription_repository.dart';

part 'payments_event.dart';
part 'payments_state.dart';

/// Ödəniş tarixçəsi.
class PaymentsBloc extends Bloc<PaymentsEvent, PaymentsState> {
  PaymentsBloc(this._repository) : super(const PaymentsState()) {
    on<PaymentsStarted>(_onStarted, transformer: restartable());
  }

  final SubscriptionRepository _repository;

  Future<void> _onStarted(PaymentsStarted event, Emitter<PaymentsState> emit) async {
    if (state.payments.isEmpty) emit(const PaymentsState(status: LoadStatus.loading));
    switch (await _repository.getPayments()) {
      case Ok(:final value):
        emit(PaymentsState(status: LoadStatus.success, payments: value));
      case Err(:final failure):
        emit(PaymentsState(status: LoadStatus.failure, payments: state.payments, failure: failure));
    }
    event.completer?.complete();
  }
}
