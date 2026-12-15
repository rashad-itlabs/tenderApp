/// Məlumat yükləyən ekranlar üçün.
enum LoadStatus {
  initial,
  loading,
  success,
  failure;

  bool get isLoading => this == loading || this == initial;
}

/// Form göndərən ekranlar üçün.
enum FormStatus {
  initial,
  submitting,
  success,
  failure;

  bool get isSubmitting => this == submitting;
}
