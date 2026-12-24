import 'dart:io';

import 'package:test/test.dart';

void main() {
  final checker = File('tool/check_release.dart').absolute.path;
  final dart =
      '${File(Platform.resolvedExecutable).parent.path}/'
      'dart${Platform.isWindows ? '.exe' : ''}';
  late Directory fixture;

  setUp(() {
    fixture = Directory.systemTemp.createTempSync('khmer-release-check-');
    File('${fixture.path}/pubspec.yaml').writeAsStringSync('version: 1.0.3\n');
    File('${fixture.path}/CHANGELOG.md').writeAsStringSync('## 1.0.3\n');
    File(
      '${fixture.path}/README.md',
    ).writeAsStringSync('### New in 1.0.3\nkhmer_lunar_chhankitek: ^1.0.3\n');
  });
  tearDown(() => fixture.deleteSync(recursive: true));

  Future<ProcessResult> check({String? tag, bool githubTag = false}) =>
      Process.run(
        dart,
        ['--suppress-analytics', 'run', checker, ?tag],
        workingDirectory: fixture.path,
        environment: {
          'GITHUB_REF_TYPE': githubTag ? 'tag' : 'branch',
          'GITHUB_REF_NAME': githubTag ? 'v1.0.2' : 'main',
        },
      );

  test('release validation accepts matching metadata and tag', () async {
    final result = await check();
    expect(result.exitCode, 0, reason: '$dart ${result.stderr}');
    expect((await check(tag: 'v1.0.3')).exitCode, 0);
  });

  test('release validation rejects stale README and changelog', () async {
    File(
      '${fixture.path}/README.md',
    ).writeAsStringSync('### New in 1.0.2\nkhmer_lunar_chhankitek: ^1.0.2\n');
    File('${fixture.path}/CHANGELOG.md').writeAsStringSync('## 1.0.2\n');
    final result = await check();
    expect(result.exitCode, 1);
    expect(result.stderr, contains('Latest changelog version'));
    expect(result.stderr, contains('README dependency'));
    expect(result.stderr, contains('New in 1.0.3'));
  });

  test(
    'release validation rejects mismatched explicit and GitHub tags',
    () async {
      expect((await check(tag: 'v1.0.2')).exitCode, 1);
      final github = await check(githubTag: true);
      expect(github.exitCode, 1);
      expect(github.stderr, contains('Release tag must be v1.0.3'));
    },
  );

  test('release validation rejects a missing package version', () async {
    File('${fixture.path}/pubspec.yaml').writeAsStringSync('name: example\n');
    final result = await check();
    expect(result.exitCode, 1);
    expect(result.stderr, contains('Missing package version'));
  });
}
