import 'package:equatable/equatable.dart';

/// Domain-layer error representation.
///
/// Failures are immutable values returned via `Result`, never thrown across
/// repository boundaries. Presentation maps these to UI messaging.
abstract class Failure extends Equatable {
  const Failure({
    required this.message,
    this.code,
  });

  /// Safe, presentation-agnostic description.
  final String message;

  /// Optional stable code for analytics or localized message lookup.
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
