sealed class Failure {
  const Failure();
}

/// The native side refused or failed a call. [code] is for debugging, not for the user.
class NativeFailure extends Failure {
  const NativeFailure(this.code);

  final String code;
}

/// The internet is off, or the site did not answer as it should.
class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// A file on the phone could not be read or written, for example because the phone is full.
class StorageFailure extends Failure {
  const StorageFailure();
}

/// A content file is missing or has a wrong shape.
class ContentFailure extends Failure {
  const ContentFailure();
}
