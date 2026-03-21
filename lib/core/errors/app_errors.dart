sealed class AppError {
  const AppError(this.message);

  final String message;

  static AppError from(Object error) {
    return UnknownError(error.toString());
  }
}

final class NetworkError extends AppError {
  const NetworkError(super.message);
}

final class UnauthorizedError extends AppError {
  const UnauthorizedError(super.message);
}

final class ValidationError extends AppError {
  const ValidationError(super.message);
}

final class DeviceAutoTimeDisabledError extends AppError {
  const DeviceAutoTimeDisabledError(super.message);
}

final class InternetSyncRequiredError extends AppError {
  const InternetSyncRequiredError(super.message);
}

final class UnknownError extends AppError {
  const UnknownError(super.message);
}
