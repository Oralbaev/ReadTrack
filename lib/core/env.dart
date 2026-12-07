class Env {
  static const useFakes = bool.fromEnvironment('USE_FAKES', defaultValue: true);
  static const name = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const collectionUrl = String.fromEnvironment('COLLECTION_BASE_URL');
  static Uri? get collectionBase {
    final uri = Uri.tryParse(collectionUrl);
    return uri != null &&
            uri.scheme == 'https' &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty &&
            !uri.hasQuery &&
            !uri.hasFragment &&
            uri.host != catalogueHost
        ? uri
        : null;
  }
}
