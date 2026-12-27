#!/bin/bash
set -e -x # exit on first error

# Golden tests compare against reference images generated on one pinned CI
# runner, so they run only when asked. Pass --goldens (or set GOLDENS=true) and
# this forwards --dart-define=GOLDENS=true to `flutter test`. See R12 in the
# spec: the switch is passed only by the pinned latest job and the golden
# regeneration job.
GOLDENS_DEFINE=""
for arg in "$@"; do
  if [ "$arg" = "--goldens" ]; then
    GOLDENS_DEFINE="--dart-define=GOLDENS=true"
  fi
done
if [ "$GOLDENS" = "true" ]; then
  GOLDENS_DEFINE="--dart-define=GOLDENS=true"
fi

###############################################################################
# COMPATIBILITY FLOOR CHECK
#
# The oldest Flutter version the pubspecs declare must be the version the
# `validate-floor` CI job runs. Otherwise we claim support for a version that
# nothing tests (#170).
###############################################################################

# Prints the lower bound of `environment.flutter` in the given pubspec, for
# example 3.47.0 for ">=3.47.0", ">=3.47.0 <4.0.0" or ^3.47.0.
pubspecFlutterFloor () {
  sed -nE "/^environment:/,/^[^[:space:]#]/ s/^[[:space:]]+flutter:[[:space:]]*[\"']?(>=|\^)?[[:space:]]*([0-9][^[:space:]\"'<#]*).*/\2/p" "$1"
}

verifyCompatibilityFloor () {
  local workflow=".github/workflows/flutter.yaml"
  local package_floor example_floor ci_floor
  package_floor=$(pubspecFlutterFloor pubspec.yaml)
  example_floor=$(pubspecFlutterFloor example/pubspec.yaml)
  ci_floor=$(sed -nE "s/^  FLUTTER_FLOOR:[[:space:]]*[\"']?([^[:space:]\"'#]+).*/\1/p" "$workflow")

  # An empty value means the check could not read a file, so it must fail too.
  if [ -z "$package_floor" ] || [ "$package_floor" != "$example_floor" ] || [ "$package_floor" != "$ci_floor" ]; then
    echo "ERROR: The Compatibility Floor is out of sync. These must be the same Flutter version:" >&2
    echo "  pubspec.yaml environment.flutter: ${package_floor:-not found}" >&2
    echo "  example/pubspec.yaml environment.flutter: ${example_floor:-not found}" >&2
    echo "  $workflow FLUTTER_FLOOR: ${ci_floor:-not found}" >&2
    exit 1
  fi

  # FLUTTER_FLOOR only counts if the floor job installs it.
  if ! sed -n '/^  validate-floor:/,/^  [^[:space:]#]/p' "$workflow" |
    grep -Eq '^[[:space:]]+flutter-version:[[:space:]]*\$\{\{ *env\.FLUTTER_FLOOR *\}\}'; then
    echo "ERROR: The validate-floor job in $workflow must set 'flutter-version: \${{ env.FLUTTER_FLOOR }}'." >&2
    exit 1
  fi
}

###############################################################################
# VERIFICATION FUNCTION FOR FLUTTER APP/PACKAGES
###############################################################################
verifyFlutter () {
  cd $1
  echo "Checking `pwd`"
  flutter --version
  flutter clean
  flutter pub get
  sh ./scripts/format.sh --set-exit-if-changed
  flutter analyze --no-pub .

  ###############################################################################
  # CODE COVERAGE
  ###############################################################################

  rm -rf coverage

  # Ensure every *_test.dart file under test/ is registered in test/all.dart.
  missing_tests=""
  while IFS= read -r test_file; do
    rel_path="${test_file#test/}"
    escaped_rel_path="${rel_path//./\\.}"
    if ! grep -Eq "^[[:space:]]*import[[:space:]]+['\"]${escaped_rel_path}['\"]" test/all.dart; then
      missing_tests="$missing_tests $test_file"
    fi
  done < <(find test -name '*_test.dart' | sort)
  if [ -n "$missing_tests" ]; then
    echo "ERROR: Test files missing from test/all.dart:$missing_tests" >&2
    exit 1
  fi

  flutter test $GOLDENS_DEFINE
  flutter test $GOLDENS_DEFINE test/all.dart
}

###############################################################################
# INVOKE VERIFICATION FUNCTIONS
###############################################################################
verifyCompatibilityFloor
verifyFlutter "."
