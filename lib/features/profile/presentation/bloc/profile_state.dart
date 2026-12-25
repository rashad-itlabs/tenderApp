part of 'profile_bloc.dart';

final class ProfileState extends Equatable {
  const ProfileState({
    this.status = LoadStatus.initial,
    this.subscription,
    this.terms = const PlanTerms(),
    this.watchedCount = 0,
    this.categoryLimit,
    this.canDelete = false,
    this.failure,
    this.testEmailStatus = FormStatus.initial,
    this.testEmail,
  });

  final LoadStatus status;
  final Subscription? subscription;

  /// Komanda üzvüdürmü və pulsuz günlər paketə əlavə olunurmu.
  final PlanTerms terms;
  final int watchedCount;
  final Failure? failure;

  /// `null` — limitsiz.
  final int? categoryLimit;

  /// Menyuda "Hesabı sil" var.
  final bool canDelete;
  final FormStatus testEmailStatus;

  /// Yoxlama məktubunun nəticəsi: `null` — göndərildi.
  final Notice<Failure?>? testEmail;

  ProfileState copyWith({
    LoadStatus? status,
    Failure? failure,
    FormStatus? testEmailStatus,
    Notice<Failure?>? testEmail,
  }) =>
      ProfileState(
        status: status ?? this.status,
        subscription: subscription,
        terms: terms,
        watchedCount: watchedCount,
        categoryLimit: categoryLimit,
        canDelete: canDelete,
        failure: failure ?? this.failure,
        testEmailStatus: testEmailStatus ?? this.testEmailStatus,
        testEmail: testEmail ?? this.testEmail,
      );

  @override
  List<Object?> get props =>
      [status, subscription, terms, watchedCount, categoryLimit, canDelete, failure, testEmailStatus, testEmail];
}
