import 'dart:io';

/// Verifies release metadata locally and verifies tag versions in GitHub CI.
void main(List<String> args) {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final version = RegExp(
    r'^version:\s*(\S+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec)?.group(1);
  if (version == null) {
    stderr.writeln('Missing package version in pubspec.yaml.');
    exitCode = 1;
    return;
  }

  final errors = <String>[];
  final changelog = File('CHANGELOG.md').readAsStringSync();
  final latest = RegExp(
    r'^## (\S+)',
    multiLine: true,
  ).firstMatch(changelog)?.group(1);
  if (latest != version) {
    errors.add('Latest changelog version must be $version; found $latest.');
  }
  final readme = File('README.md').readAsStringSync();
  if (!readme.contains('khmer_lunar_chhankitek: ^$version')) {
    errors.add('README dependency must use ^$version.');
  }
  if (!readme.contains('### New in $version')) {
    errors.add('README must include the New in $version heading.');
  }

  final tag = args.isNotEmpty
      ? args.single
      : Platform.environment['GITHUB_REF_TYPE'] == 'tag'
      ? Platform.environment['GITHUB_REF_NAME']
      : null;
  if (tag != null && tag != 'v$version') {
    errors.add('Release tag must be v$version; found $tag.');
  }
  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Release metadata verified: $version${tag == null ? '' : ' ($tag)'}.',
  );
}
