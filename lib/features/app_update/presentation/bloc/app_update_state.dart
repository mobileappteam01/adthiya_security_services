import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:equatable/equatable.dart';

sealed class AppUpdateState extends Equatable {
  const AppUpdateState();

  @override
  List<Object?> get props => const [];
}

final class AppUpdateInitial extends AppUpdateState {
  const AppUpdateInitial();
}

final class AppUpdateChecking extends AppUpdateState {
  const AppUpdateChecking();
}

final class AppUpdateUpToDate extends AppUpdateState {
  const AppUpdateUpToDate();
}

final class AppUpdateAvailable extends AppUpdateState {
  const AppUpdateAvailable(this.prompt);

  final AppUpdatePrompt prompt;

  @override
  List<Object?> get props => [prompt];
}

/// Check failed — UI should stay silent and keep the dashboard usable.
final class AppUpdateCheckFailed extends AppUpdateState {
  const AppUpdateCheckFailed();
}
