import 'package:injectable/injectable.dart';

/// Port for connectivity checks used by repositories / use cases.
///
/// Platform-specific probes (connectivity_plus, etc.) are intentionally
/// deferred. Depend on this abstraction so call sites stay stable.
// ignore: one_member_abstracts -- intentional port for DIP / Injectable binding
abstract interface class NetworkInfo {
  /// Whether the device currently has a usable network path.
  Future<bool> get isConnected;
}

/// Temporary stand-in until a platform connectivity adapter is registered.
///
/// Always reports connected so higher layers can be wired without blocking on
/// native plugins. Replace via DI (`as: NetworkInfo`) when ready.
@LazySingleton(as: NetworkInfo)
class DeferredNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}
