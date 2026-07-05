import 'package:equatable/equatable.dart';

enum FailureType {
  network,
  timeout,
  rateLimited,
  notFound,
  permissionDenied,
  locationDisabled,
  unauthorized,
  cache,
  unknown,
}

class Failure extends Equatable {
  const Failure({
    required this.message,
    this.type = FailureType.unknown,
    this.cause,
  });

  final String message;
  final FailureType type;
  final Object? cause;

  @override
  List<Object?> get props => [message, type, cause];
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Errore di rete', super.cause})
      : super(type: FailureType.network);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message = 'Timeout della richiesta'})
      : super(type: FailureType.timeout);
}

class RateLimitedFailure extends Failure {
  const RateLimitedFailure({super.message = 'Troppe richieste. Riprova tra poco.'})
      : super(type: FailureType.rateLimited);
}

class LocationPermissionFailure extends Failure {
  const LocationPermissionFailure({
    super.message = 'Permesso posizione negato',
  }) : super(type: FailureType.permissionDenied);
}

class LocationDisabledFailure extends Failure {
  const LocationDisabledFailure({
    super.message = 'GPS disattivato',
  }) : super(type: FailureType.locationDisabled);
}

class OfflineFailure extends Failure {
  const OfflineFailure({super.message = 'Sei offline'})
      : super(type: FailureType.network);
}
