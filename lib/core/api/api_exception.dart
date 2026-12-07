import 'dart:developer';

import 'package:flutter/foundation.dart';

sealed class ApiException implements Exception {
  const ApiException();

  String get message => switch (this) {
    UnauthorizedException() => 'Your session expired. Sign in again.',
    NotFoundException() => 'This item no longer exists.',
    NoConnectionException() =>
      'Unable to connect. Check your connection and retry.',
    ServerException(:final statusCode) =>
      'Server error (HTTP $statusCode). Please retry.',
    ClientException(:final statusCode) =>
      'The request failed (HTTP $statusCode).',
    BadResponseException() => 'The server returned unexpected data.',
    ConfigurationException() => 'The collection service is not configured.',
    StorageException() =>
      'Could not access saved data on this device. Please retry.',
  };
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode);
  final int statusCode;
}

final class ClientException extends ApiException {
  const ClientException(this.statusCode);
  final int statusCode;
}

final class BadResponseException extends ApiException {
  BadResponseException(this.resource, [this.field]) {
    if (kDebugMode) {
      log('Invalid response: $resource, field: $field', name: 'api');
    }
  }

  final String resource;
  final String? field;
}

final class StorageException extends ApiException {
  const StorageException();
}

final class ConfigurationException extends ApiException {
  const ConfigurationException();
}
