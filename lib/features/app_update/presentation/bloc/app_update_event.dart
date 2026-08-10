import 'package:equatable/equatable.dart';

sealed class AppUpdateEvent extends Equatable {
  const AppUpdateEvent();

  @override
  List<Object?> get props => const [];
}

final class AppUpdateCheckRequested extends AppUpdateEvent {
  const AppUpdateCheckRequested();
}
