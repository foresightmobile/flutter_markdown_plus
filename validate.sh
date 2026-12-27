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
verifyFlutter "."
