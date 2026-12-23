# Vercel deployment

This repository builds its web output with the public Qorvexa compiler. No GitHub personal access token, private package credential, or extra environment variable is required.

- Vercel build command: `bash scripts/vercel-build.sh`
- Compiler source: `https://github.com/Tajudeen001-security/Qorvexa`
- Compiler revision: `aaa95e07b37b2bcea75fdc12f601198c473278ec` (pinned for reproducible builds)
- Build steps: fetch the pinned compiler source, compile the Qorvexa CLI with Cargo, run `qorvexa project-check qorvexa.project.json`, then run `qorvexa project-build-web qorvexa.project.json dist`
- Vercel output directory: `dist/`

## Deploy

The Vercel project should be connected to this repository's `main` branch. Use the included `vercel.json`; no environment variables are needed for the compiler build. Every deployment fetches the same pinned Qorvexa revision, so a later change to the compiler's default branch cannot silently change this site's build.

## Reusing this setup in other Qorvexa projects

Copy `scripts/vercel-build.sh` and `vercel.json` into another Qorvexa web project, then update the project manifest and pinned compiler revision when intentionally upgrading Qorvexa. The compiler repository must remain publicly readable for anonymous build environments.

## Current deployment boundary

This Vercel target publishes the static Qorvexa-generated website. It does not run Qorvexa backend handler source as Vercel serverless functions. The backend handlers remain available for local execution through `qorvexa project-serve`. Online reservations, orders, checkout, persistent bag state, and menu administration are not connected yet.
