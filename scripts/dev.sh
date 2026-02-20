#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_MAIN_CLASS="tum.franca.main.MainApp"
FRANCA_CORE_JAR="repo/org.franca.core-0.13.1-SNAPSHOT.jar"
FRANCA_DSL_JAR="repo/org.franca.core.dsl-0.13.1-SNAPSHOT.jar"

usage() {
  cat <<'EOF'
Usage: ./scripts/dev.sh <command>

Commands:
  check   Validate local prerequisites and project files
  setup   Install local Franca snapshot jars into Maven local repository
  build   Build the app and copy runtime dependencies
  run     Run the app from target/classes + target/dependency
  start   setup + build + run
  help    Show this help
EOF
}

require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd"
    exit 1
  fi
}

check_java_version() {
  local java_major
  java_major="$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | awk -F. '{print $1}')"
  if [[ -z "$java_major" ]]; then
    echo "Unable to detect Java version."
    exit 1
  fi

  if (( java_major < 17 )); then
    echo "Java 17+ is required. Detected Java $java_major."
    exit 1
  fi
}

check_prerequisites() {
  require_cmd java
  require_cmd mvn
  check_java_version

  if [[ ! -f "$FRANCA_CORE_JAR" ]]; then
    echo "Missing file: $FRANCA_CORE_JAR"
    exit 1
  fi
  if [[ ! -f "$FRANCA_DSL_JAR" ]]; then
    echo "Missing file: $FRANCA_DSL_JAR"
    exit 1
  fi
}

setup_local_artifacts() {
  check_prerequisites
  mvn install:install-file \
    -Dfile="$FRANCA_CORE_JAR" \
    -DgroupId=org.franca.core \
    -DartifactId=org.franca.core \
    -Dversion=0.13.1-SNAPSHOT \
    -Dpackaging=jar \
    -DgeneratePom=true

  mvn install:install-file \
    -Dfile="$FRANCA_DSL_JAR" \
    -DgroupId=org.franca.core.dsl \
    -DartifactId=org.franca.core.dsl \
    -Dversion=0.13.1-SNAPSHOT \
    -Dpackaging=jar \
    -DgeneratePom=true
}

build_project() {
  check_prerequisites
  mvn -U -DskipTests clean package dependency:copy-dependencies
}

run_app() {
  check_prerequisites

  if [[ ! -d target/dependency || ! -f target/classes/MainApp.fxml ]]; then
    echo "Build output missing. Running build first."
    build_project
  fi

  local module_path classpath javafx_cache_dir
  module_path="$(find target/dependency -name 'javafx-*.jar' -print | paste -sd ':' -)"
  classpath="target/classes:$(find target/dependency -name '*.jar' -print | paste -sd ':' -)"
  javafx_cache_dir="$ROOT_DIR/target/.openjfx-cache"

  if [[ -z "$module_path" ]]; then
    echo "No JavaFX jars found in target/dependency. Run './scripts/dev.sh build' first."
    exit 1
  fi

  mkdir -p "$javafx_cache_dir"

  java --enable-native-access=javafx.graphics \
    --add-opens java.base/java.lang=ALL-UNNAMED \
    --add-opens java.base/java.lang.reflect=ALL-UNNAMED \
    -Djavafx.cachedir="$javafx_cache_dir" \
    --module-path "$module_path" \
    --add-modules javafx.controls,javafx.fxml,javafx.swing \
    -cp "$classpath" \
    "$APP_MAIN_CLASS"
}

start_app() {
  setup_local_artifacts
  build_project
  run_app
}

main() {
  local cmd="${1:-help}"
  case "$cmd" in
    check)
      check_prerequisites
      echo "Environment looks good."
      ;;
    setup)
      setup_local_artifacts
      ;;
    build)
      build_project
      ;;
    run)
      run_app
      ;;
    start)
      start_app
      ;;
    help|-h|--help)
      usage
      ;;
    *)
      echo "Unknown command: $cmd"
      usage
      exit 1
      ;;
  esac
}

main "$@"
