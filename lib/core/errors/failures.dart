class AppFailure implements Exception {
  const AppFailure(this.message, {this.noInternet = false});
  final String message;
  final bool noInternet;
  @override
  String toString() => message;
}

/// Turns any thrown object into a user-facing message.
String failureMessage(Object error) => error is AppFailure
    ? error.message
    : 'Something went wrong. Please try again.';

bool isNoInternet(Object error) => error is AppFailure && error.noInternet;
