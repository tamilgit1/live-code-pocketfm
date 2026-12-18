import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_code/core/constants/app_config.dart';

void main() {
  test('The selected flavor supplies the default remote URL', () {
    const urls = {
      'dev': String.fromEnvironment('DEV_API_BASE_URL'),
      'staging': String.fromEnvironment('STAGING_API_BASE_URL'),
      'prod': String.fromEnvironment('PROD_API_BASE_URL'),
    };
    final expected = const bool.hasEnvironment('API_BASE_URL')
        ? const String.fromEnvironment('API_BASE_URL')
        : urls[appFlavor ?? 'dev'];
    expect(AppConfig.baseUrl, expected);
    expect(
      AppConfig.source,
      const bool.hasEnvironment('DATA_SOURCE')
          ? const String.fromEnvironment('DATA_SOURCE')
          : expected == ''
          ? 'mock'
          : 'remote',
    );
  });
}
