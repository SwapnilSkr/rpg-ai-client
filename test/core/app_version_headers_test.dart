import 'package:everlore/core/app_version_headers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<Map<String, String>> _headersFor(String version, String build) {
  PackageInfo.setMockInitialValues(
    appName: 'Everlore',
    packageName: 'app.everlore',
    version: version,
    buildNumber: build,
    buildSignature: '',
  );
  AppVersionHeaders.resetForTest();
  return AppVersionHeaders.get();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a valid version and build give both headers', () async {
    expect(await _headersFor('1.0.17', '20'), {
      'X-Everlore-Version': '1.0.17',
      'X-Everlore-Build': '20',
    });
  });

  test('a non-semver version drops the version header', () async {
    expect(await _headersFor('1.0', '20'), {'X-Everlore-Build': '20'});
    expect(await _headersFor('1.0.17-beta', '20'), {'X-Everlore-Build': '20'});
  });

  test('a zero or unparseable build drops the build header', () async {
    expect(await _headersFor('1.0.17', '0'), {'X-Everlore-Version': '1.0.17'});
    expect(await _headersFor('1.0.17', 'abc'), {'X-Everlore-Version': '1.0.17'});
  });

  test('the platform read happens once', () async {
    expect(await _headersFor('1.0.17', '20'), isNotEmpty);
    PackageInfo.setMockInitialValues(
      appName: 'x', packageName: 'x', version: '9.9.9', buildNumber: '99',
      buildSignature: '',
    );
    expect((await AppVersionHeaders.get())['X-Everlore-Version'], '1.0.17');
  });
}
