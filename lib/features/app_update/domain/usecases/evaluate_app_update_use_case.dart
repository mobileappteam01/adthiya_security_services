import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/core/utils/version_compare.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_platform_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_version_provider.dart';
import 'package:injectable/injectable.dart';

/// Fetches remote update config and returns a prompt when an update is needed.
@injectable
class EvaluateAppUpdateUseCase {
  EvaluateAppUpdateUseCase(
    this._repository,
    this._versionProvider,
    this._platformProvider,
  );

  final AppUpdateRepository _repository;
  final AppVersionProvider _versionProvider;
  final AppPlatformProvider _platformProvider;

  Future<Result<AppUpdatePrompt?>> execute() async {
    final platform = _platformProvider.appUpdatePlatform;
    final result = await _repository.getAppUpdate(platform: platform);

    switch (result) {
      case FailureResult(:final failure):
        return FailureResult(failure);
      case Success(:final data):
        if (!data.appliesToPlatform) {
          return const Success(null);
        }

        final currentVersion = await _versionProvider.currentVersion();
        if (!VersionCompare.isOlderThan(currentVersion, data.version)) {
          return const Success(null);
        }

        return Success(
          AppUpdatePrompt(
            config: data,
            currentVersion: currentVersion,
          ),
        );
    }
  }
}
