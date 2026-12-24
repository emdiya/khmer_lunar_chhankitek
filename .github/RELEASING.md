# Publishing a release

CI runs on pull requests and pushes to `main`. It checks Dart 3.11.0 and
stable on Linux, plus stable on Intel macOS and Windows. Checks include analysis,
tests, release metadata, and examples. Linux stable also runs timezone checks,
JavaScript compilation, and a package publishing dry-run. Formatting is checked
with Dart 3.11.0 so changes to newer SDK formatters do not create conflicts.

The macOS job uses `macos-15-intel` to avoid the ARM runner capacity queue.

Pushing a release tag runs the same CI checks again. Only after all checks pass
does the official Dart publishing workflow upload the package to pub.dev.
Authentication uses GitHub OIDC; no pub.dev token or credentials file is needed.

## One-time pub.dev setup

An uploader or publisher admin must enable this setting before the first
workflow release:

1. Open <https://pub.dev/packages/khmer_lunar_chhankitek/admin>.
2. Under **Automated publishing**, enable **Publishing from GitHub Actions**.
3. Set the repository to `emdiya/khmer_lunar_chhankitek`.
4. Set the tag pattern to `v{{version}}`.
5. Save the settings.

This workflow does not specify a GitHub deployment environment. Leave that
requirement disabled on pub.dev unless you also configure the matching
`environment` input on the reusable publishing workflow.

See the [official automated publishing guide](https://dart.dev/tools/pub/automated-publishing).

## Release a version

1. Update `version` in `pubspec.yaml`.
2. Add the matching version at the top of `CHANGELOG.md`.
3. Update the README installation constraint and `New in` heading.
4. Run the local checks:

   ```bash
   dart pub get
   dart run tool/check_release.dart v1.0.3
   dart format --output=none --set-exit-if-changed lib test example tool
   dart analyze --fatal-infos
   dart test
   ```

5. Commit the reviewed changes, including new files, and push them to `main`.
   Include the banner asset so its public GitHub URL is available.
6. From that release commit, create and push the version tag:

   ```bash
   git tag v1.0.3
   git push origin v1.0.3
   ```

Replace `1.0.3` with the new version for later releases. Tags must match the
package version exactly. The configured trigger accepts stable `vX.Y.Z` tags;
it does not publish prereleases or publish on branch pushes alone.

Watch the [Actions runs](https://github.com/emdiya/khmer_lunar_chhankitek/actions).
If validation fails, publishing is skipped. If publishing fails, inspect its
logs and confirm the pub.dev settings before retrying the failed job. A version
already published to pub.dev cannot be overwritten; use a new version for
subsequent changes.
