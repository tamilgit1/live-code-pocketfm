import 'package:flutter/services.dart' show appFlavor;

abstract final class AppConfig {
  static const local = 'local';
  static const mock = 'mock';
  static const remote = 'remote';
  static const sourceKey = 'DATA_SOURCE';
  static const urlKey = 'API_BASE_URL';
  static const mockBaseUrl = 'https://quiz.invalid';

  static const dev = 'dev';
  static const staging = 'staging';
  static const prod = 'prod';
  static const flavor = appFlavor ?? dev;

  static const devUrl = String.fromEnvironment('DEV_API_BASE_URL');
  static const stagingUrl = String.fromEnvironment('STAGING_API_BASE_URL');
  static const prodUrl = String.fromEnvironment('PROD_API_BASE_URL');
  static const _flavorUrl = flavor == prod
      ? prodUrl
      : flavor == staging
      ? stagingUrl
      : flavor == dev
      ? devUrl
      : '';

  static const baseUrl = String.fromEnvironment(
    urlKey,
    defaultValue: _flavorUrl,
  );
  static const source = String.fromEnvironment(
    sourceKey,
    defaultValue: baseUrl == '' ? mock : remote,
  );
}
