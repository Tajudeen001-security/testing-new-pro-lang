# Qorvexa build and deployment

This repository builds its web output with the public Qorvexa compiler. No GitHub personal access token, private package credential, or extra environment variable is required.

- Vercel build command: `bash scripts/vercel-build.sh`
- Compiler source: `https://github.com/Tajudeen001-security/Qorvexa`
- Compiler revision: `885651f30f6f684aa4be3814493b2c7db8c51ec2` (pinned for reproducible builds)
- Build steps: fetch the pinned compiler source, run focused CLI web-builder tests plus VM-linker, raster, rich UI, AI policy/tool/streaming and realtime event library tests; compile and render the social-feed example; validate the AI workspace example; validate and build the multi-route social application starter, compile the Qorvexa CLI with Cargo, run `qorvexa project-check qorvexa.project.json`, then run `qorvexa project-build-web qorvexa.project.json dist`
- Browser runtime: bundled inside the compiler; this application repository does not contain hand-maintained JavaScript runtime files
- Vercel output directory: `dist/`

## Deploy

For Vercel, connect the project to this repository's `main` branch and use the included `vercel.json`. No environment variables are needed for the compiler build. Every deployment fetches the same pinned Qorvexa revision, so a later change to the compiler's default branch cannot silently change this site's build.

## Reusing this setup in other Qorvexa projects

Copy `scripts/vercel-build.sh` and `vercel.json` into another Qorvexa web project, then update the project manifest and pinned compiler revision when intentionally upgrading Qorvexa. The compiler repository must remain publicly readable for anonymous build environments. Do not add a project `runtimeDir` unless deliberately overriding the compiler's bundled runtime.

## Current deployment boundary

The static hosting target publishes the Qorvexa-generated website. Its source pages, application routes and backend handlers are authored as `.qvx` Qorvexa files. The compiler includes browser adapter assets in `dist/` during the web build; any JavaScript in that generated output is a browser target artifact, not application source. It does not run Qorvexa backend handler source as Vercel serverless functions. The backend handlers remain available for local execution through `qorvexa project-serve`. Online reservations, orders, checkout, persistent bag state, and menu administration are not connected yet.


## Cloudflare Pages production deployment

The separate Cloudflare Pages project `ember-and-olive-qorvexa` is connected to this public GitHub repository's `main` branch. It uses the same build command and publishes `dist/`.

- Build command: `bash scripts/vercel-build.sh`
- Output directory: `dist`
- Project domain: [ember-and-olive-qorvexa.pages.dev](https://ember-and-olive-qorvexa.pages.dev)
- Latest successful deployment using compiler `9bd3473312f58486dda1902b5e34fd99be88cfe4` (focused UI, AI policy/tool, realtime event and example-render tests passed): [deployment d56a88b4](https://d56a88b4.ember-and-olive-qorvexa.pages.dev)

The deployment is a static website. The Qorvexa backend handler source is validated and can be run locally with `qorvexa project-serve`; Cloudflare Pages is not currently configured with a serverless adapter, database or reservation API.
