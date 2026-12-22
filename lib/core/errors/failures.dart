class AppFailure implements Exception {
  const AppFailure(this.message, {this.noInternet = false});
  final String message;
  final bool noInternet;
  @override
  String toString() => message;
}

String failureMessage(Object error) => error is AppFailure
    ? error.message
    : 'Something went wrong. Please try again.';

bool isNoInternet(Object error) => error is AppFailure && error.noInternet;
