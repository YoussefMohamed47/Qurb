sealed class Failure {
  const Failure();
}

/// The native side refused or failed a call. [code] is for debugging, not for the user.
class NativeFailure extends Failure {
  const NativeFailure(this.code);

  final String code;
}
