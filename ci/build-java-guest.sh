#!/usr/bin/env bash
# Build outside the guest checkout. Keep ci/verify-native-harness.sh and its
# exact source, identity, stderr and six-case receipt requirements unchanged.
set -euo pipefail
cd "$GITHUB_WORKSPACE/compiler"
test "$(git rev-parse HEAD)" = 67ff8ad05b710229029c8becde896dde8a5dd726
test "$(git rev-parse 'HEAD^{tree}')" = ad4dd2b182cdba4486945bbba4adbc61ce737807
test -z "$(git status --porcelain)"
git log -1 --format='compiler_commit=%H compiler_tree=%T'
mvn -B -ntp -q -Dmaven.test.skip=true compile dependency:build-classpath \
  -Dmdep.outputFile="$RUNNER_TEMP/classpath"
jar --create --file "$RUNNER_TEMP/compiler.jar" -C target/classes .
cd "$RUNNER_TEMP"
IFS=: read -r -a jars < <(cat classpath; echo)
sha256sum compiler.jar classpath "${jars[@]}" > compiler.sha256
digest=$(sha256sum compiler.sha256 | cut -d' ' -f1)
echo "COMPILER_MANIFEST_SHA256=$digest" | tee -a "$GITHUB_ENV"
