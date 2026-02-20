# Service Visualisation

JavaFX desktop application for modelling and visualising services based on Franca models.

## What it does

- Parses Franca-related models and metadata
- Creates visual service/group hierarchies
- Supports editing/grouping workflows
- Provides metrics for comparing modelling approaches

## Repository Layout

- `src/`: application source code
- `documentation/`: project documentation
- `franca/franca-master-5/`: local Franca framework sources
- `repo/`: local jar artifacts used by this project

## Prerequisites

- macOS (Intel or Apple Silicon) / Linux / Windows
- JDK 17+ (recommended for current setup)
- Maven 3.x

## First-Time Setup

This project depends on two local Franca snapshot artifacts. Install them once:

```bash
mvn install:install-file \
  -Dfile=repo/org.franca.core-0.13.1-SNAPSHOT.jar \
  -DgroupId=org.franca.core \
  -DartifactId=org.franca.core \
  -Dversion=0.13.1-SNAPSHOT \
  -Dpackaging=jar \
  -DgeneratePom=true

mvn install:install-file \
  -Dfile=repo/org.franca.core.dsl-0.13.1-SNAPSHOT.jar \
  -DgroupId=org.franca.core.dsl \
  -DartifactId=org.franca.core.dsl \
  -Dversion=0.13.1-SNAPSHOT \
  -Dpackaging=jar \
  -DgeneratePom=true
```

## Build

```bash
mvn -U -DskipTests clean package dependency:copy-dependencies
```

## Run

```bash
JP=$(ls target/dependency/javafx-*.jar | tr '\n' ':')
CP="target/classes:$(ls target/dependency/*.jar | tr '\n' ':')"
java --enable-native-access=javafx.graphics \
  --module-path "$JP" \
  --add-modules javafx.controls,javafx.fxml,javafx.swing \
  -cp "$CP" \
  tum.franca.main.MainApp
```

## Troubleshooting

- Missing Franca artifacts:
  - Re-run the two `mvn install:install-file` commands above.
- JavaFX module/classpath issues:
  - Re-run `mvn -U -DskipTests clean package dependency:copy-dependencies`.
- If `target/` creates lots of file changes:
  - `target/` is git-ignored in `.gitignore`.

## Notes

This project started as a bachelor thesis project at TUM and has been adapted here for modern local builds.
