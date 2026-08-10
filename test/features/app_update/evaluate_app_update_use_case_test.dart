import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_platform_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_version_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/usecases/evaluate_app_update_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeRepository repository;
  late _FakeVersionProvider versionProvider;
  late _FakePlatformProvider platformProvider;
  late EvaluateAppUpdateUseCase useCase;

  setUp(() {
    repository = _FakeRepository();
    versionProvider = _FakeVersionProvider('1.0.0');
    platformProvider = _FakePlatformProvider('android');
    useCase = EvaluateAppUpdateUseCase(
      repository,
      versionProvider,
      platformProvider,
    );
  });

  AppUpdateConfig config({
    String version = '1.2.0',
    bool forceUpdate = false,
    bool appliesToPlatform = true,
  }) {
    return AppUpdateConfig(
      title: 'Update',
      description: 'Please update',
      version: version,
      forceUpdate: forceUpdate,
      updateTo: 'both',
      appliesToPlatform: appliesToPlatform,
      submitText: 'Update Now',
      ignoreText: 'Later',
      storeUrl: 'https://example.com/store',
    );
  }

  test('returns prompt when current version is older and applies', () async {
    repository.result = Success(config(forceUpdate: true));

    final result = await useCase.execute();
    expect(result, isA<Success<AppUpdatePrompt?>>());
    final prompt = (result as Success<AppUpdatePrompt?>).data;
    expect(prompt, isNotNull);
    expect(prompt!.isForceUpdate, isTrue);
    expect(prompt.currentVersion, '1.0.0');
    expect(prompt.config.version, '1.2.0');
    expect(repository.lastPlatform, 'android');
  });

  test('returns null when already up to date', () async {
    repository.result = Success(config(version: '1.0.0'));

    final result = await useCase.execute();
    expect((result as Success<AppUpdatePrompt?>).data, isNull);
  });

  test('returns null when applies_to_platform is false', () async {
    repository.result = Success(config(appliesToPlatform: false));

    final result = await useCase.execute();
    expect((result as Success<AppUpdatePrompt?>).data, isNull);
  });

  test('preserves optional force_update false', () async {
    repository.result = Success(config(forceUpdate: false));

    final result = await useCase.execute();
    final prompt = (result as Success<AppUpdatePrompt?>).data;
    expect(prompt!.isForceUpdate, isFalse);
  });

  test('propagates repository failure', () async {
    repository.result = const FailureResult(
      NetworkFailure(message: 'offline', code: 'offline'),
    );

    final result = await useCase.execute();
    expect(result, isA<FailureResult<AppUpdatePrompt?>>());
  });
}

class _FakeRepository implements AppUpdateRepository {
  Result<AppUpdateConfig>? result;
  String? lastPlatform;

  @override
  Future<Result<AppUpdateConfig>> getAppUpdate({required String platform}) async {
    lastPlatform = platform;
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
