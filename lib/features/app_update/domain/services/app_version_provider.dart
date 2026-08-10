/// Provides the installed app version for update comparison.
abstract interface class AppVersionProvider {
  Future<String> currentVersion();
}
