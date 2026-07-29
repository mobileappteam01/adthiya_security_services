import 'package:adithya_security_services/core/network/dio_factory.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Registers Dio composition for the networking infrastructure.
///
/// Feature API clients and repositories are not registered here.
@module
abstract class NetworkModule {
  /// Shared [Dio] instance produced by [DioFactory].
  ///
  /// Prefer injecting [DioClient] in application code; [Dio] exists so the
  /// factory-built client can be shared as a singleton.
  @lazySingleton
  Dio dio(DioFactory dioFactory) => dioFactory.create();
}
