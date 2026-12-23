# Vercel deployment

This repository is configured to build its web output with the Qorvexa compiler rather than a JavaScript framework.

- Vercel build command: `bash scripts/vercel-build.sh`
- Compiler source: Qorvexa repository, pinned to commit `aaa95e07b37b2bcea75fdc12f601198c473278ec`
- Build command executed by the script: `qorvexa project-check qorvexa.project.json` followed by `qorvexa project-build-web qorvexa.project.json dist`
- Vercel output directory: `dist/`

The build script installs a minimal Rust toolchain only when Cargo is unavailable, checks out the pinned compiler revision, compiles it, validates the project, and builds the website.

## Current deployment boundary

This Vercel target publishes the static Qorvexa-generated website. It does not run the Qorvexa backend handler source as a Vercel serverless function. The backend handlers remain available for local execution through `qorvexa project-serve`. Online reservations, orders, checkout, persistent bag state, and menu administration are not connected.

The compiler is pinned for reproducibility. Update `QORVEXA_REF` in `scripts/vercel-build.sh` deliberately when testing a newer compiler revision.
