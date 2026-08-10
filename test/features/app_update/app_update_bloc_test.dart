import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_platform_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_version_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/usecases/evaluate_app_update_use_case.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_event.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeRepository repository;
  late AppUpdateBloc bloc;

  setUp(() {
    repository = _FakeRepository();
    bloc = AppUpdateBloc(
      EvaluateAppUpdateUseCase(
        repository,
        _FakeVersionProvider('1.0.0'),
        _FakePlatformProvider('android'),
      ),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  AppUpdateConfig config({
    String version = '1.2.0',
    bool forceUpdate = false,
  }) {
    return AppUpdateConfig(
      title: 'Update',
      description: 'Body',
      version: version,
      forceUpdate: forceUpdate,
      updateTo: 'android',
      appliesToPlatform: true,
      submitText: 'Update Now',
      ignoreText: 'Later',
    );
  }

  test('emits available when prompt is returned', () async {
    repository.result = Success(config(forceUpdate: true));

    expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AppUpdateChecking>(),
        isA<AppUpdateAvailable>().having(
          (s) => s.prompt.isForceUpdate,
          'force',
          isTrue,
        ),
      ]),
    );

    bloc.add(const AppUpdateCheckRequested());
  });

  test('emits up to date when versions match', () async {
    repository.result = Success(config(version: '1.0.0'));

    expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AppUpdateChecking>(),
        isA<AppUpdateUpToDate>(),
      ]),
    );

    bloc.add(const AppUpdateCheckRequested());
  });

  test('emits silent failure on error', () async {
    repository.result = const FailureResult(
      NetworkFailure(message: 'offline', code: 'offline'),
    );

    expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AppUpdateChecking>(),
        isA<AppUpdateCheckFailed>(),
      ]),
    );

    bloc.add(const AppUpdateCheckRequested());
  });
}

class _FakeRepository implements AppUpdateRepository {
  Result<AppUpdateConfig>? result;

  @override
  Future<Result<AppUpdateConfig>> getAppUpdate({required String platform}) async {
    return result!;
  }
}

class _FakeVersionProvider implements AppVersionProvider {
  _FakeVersionProvider(this.version);

  final String version;

  @override
  Future<String> currentVersion() async => version;
}

class _FakePlatformProvider implements AppPlatformProvider {
  _FakePlatformProvider(this.appUpdatePlatform);

  @override
  final String appUpdatePlatform;
}
