/// Resolves backend media paths against the configured storage base URL.
///
/// Backend paths typically look like `/storage/employees/photos/x.jpg` or
/// `/storage/app-updates/banner.jpg`. The [storageBaseUrl] already ends with
/// `/storage/`, so a leading `storage/` segment is stripped before joining.
abstract final class MediaUrlResolver {
  /// Builds an absolute media URL, or `null` when [path] is empty.
  ///
  /// Absolute `http`/`https` URLs are returned unchanged.
  static String? resolve(
    String? path, {
    required String storageBaseUrl,
  }) {
    if (path == null) {
      return null;
    }
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    var relative = trimmed;
    while (relative.startsWith('/')) {
      relative = relative.substring(1);
    }
    if (relative.startsWith('storage/')) {
      relative = relative.substring('storage/'.length);
    }

    final base = storageBaseUrl.endsWith('/')
        ? storageBaseUrl
        : '$storageBaseUrl/';
    return '$base$relative';
  }
}
