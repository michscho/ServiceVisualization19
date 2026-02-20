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
- JDK 17+
- Maven 3.x

## Quick Start

1. Make scripts executable (once):

```bash
chmod +x start.sh scripts/dev.sh
```

2. Start the app:

```bash
./start.sh
```

This runs `setup + build + run` in one command.

## Dev Script Commands

Use `scripts/dev.sh` for individual steps:

```bash
./scripts/dev.sh check   # validates Java/Maven and required local jars
./scripts/dev.sh setup   # installs Franca snapshots into local ~/.m2
./scripts/dev.sh build   # mvn clean package + copy dependencies
./scripts/dev.sh run     # runs app from build output
./scripts/dev.sh start   # setup + build + run
```

## Troubleshooting

- `Missing required command: java` or `mvn`:
  - Install JDK 17+ and Maven 3.x, then re-run `./scripts/dev.sh check`.
- `Missing file: repo/org.franca...jar`:
  - Verify the repo was cloned with the `repo/` directory intact.
- JavaFX module/classpath issues:
  - Re-run `./scripts/dev.sh build`.

## Notes

This project started as a bachelor thesis project at TUM and has been adapted here for modern local builds.
