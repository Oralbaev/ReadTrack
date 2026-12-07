import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';
import 'json_fields.dart';
import 'socket_error.dart';

class ApiClient {
  ApiClient(
    this._client,
    this._store, {
    this.protectedOrigin,
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 10),
  });

  factory ApiClient.production(
    SecureStore store, {
    String? protectedOrigin,
    Future<void> Function()? onUnauthorized,
  }) => ApiClient(
    http.Client(),
    store,
    protectedOrigin: protectedOrigin,
    onUnauthorized: onUnauthorized,
  );

  final http.Client _client;
  final SecureStore _store;
  final String? protectedOrigin;
  final Future<void> Function()? onUnauthorized;
  final Duration timeout;

  Future<Object?> get(Uri uri, {bool authorized = false}) =>
      _send('GET', uri, authorized: authorized);
  Future<Object?> post(Uri uri, Json body, {bool authorized = false}) =>
      _send('POST', uri, body: body, authorized: authorized);
  Future<Object?> put(Uri uri, Json body, {bool authorized = false}) =>
      _send('PUT', uri, body: body, authorized: authorized);
  Future<void> delete(Uri uri, {bool authorized = false}) async {
    await _send('DELETE', uri, authorized: authorized);
  }

  Future<Object?> _send(
    String method,
    Uri uri, {
    Json? body,
    required bool authorized,
  }) async {
    if (uri.scheme != 'https' ||
        (authorized && uri.origin != protectedOrigin)) {
      throw const ConfigurationException();
    }
    final timer = Stopwatch()..start();
    int? status;
    try {
      final request = http.Request(method, uri)
        ..followRedirects = false
        ..headers['Accept'] = 'application/json';
      String? token;
      if (authorized) {
        token = await _store.readToken();
        if (token != null) request.headers['Authorization'] = 'Bearer $token';
      }
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      status = response.statusCode;
      if (status == 401) {
        if (authorized && token != null && token == await _store.readToken()) {
          await onUnauthorized?.call();
        }
        throw const UnauthorizedException();
      }
      if (status == 404) throw const NotFoundException();
      if (status >= 500) throw ServerException(status);
      if (status < 200 ||
          status >= 300 ||
          (method == 'POST' && status != 201)) {
        throw ClientException(status);
      }
      if (status == 204 || method == 'DELETE') return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const NoConnectionException();
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on FormatException {
      throw BadResponseException(uri.path);
    } finally {
      if (kDebugMode) {
        log(
          '$method ${uri.path} ${status ?? '-'} ${timer.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void close() => _client.close();
}
