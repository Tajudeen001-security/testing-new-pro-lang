# Vercel deployment

This repository is configured to build its web output with the Qorvexa compiler rather than a JavaScript framework.

- Vercel build command: `bash scripts/vercel-build.sh`
- Compiler source: private Qorvexa repository, pinned to commit `aaa95e07b37b2bcea75fdc12f601198c473278ec`
- Build command executed by the script: `qorvexa project-check qorvexa.project.json` followed by `qorvexa project-build-web qorvexa.project.json dist`
- Vercel output directory: `dist/`

## Required Vercel environment variable

The Qorvexa compiler repository is private. Vercel's build container cannot clone it anonymously. Create a GitHub fine-grained personal access token with **read-only Contents access to only** `Tajudeen001-security/Qorvexa`, then add it to the Vercel project named `ember-and-olive` as the encrypted environment variable:

`QORVEXA_GITHUB_TOKEN`

Enable it for Production and Preview, then redeploy. The build script uses the token only as a temporary Git HTTP authorization header; it does not put the token in the repository URL or print it.

The Vercel project is already connected to `Tajudeen001-security/testing-new-pro-lang` on `main`. The first deployment was attempted but failed at compiler checkout because this private-repository credential is not configured.

## Current deployment boundary

This Vercel target publishes the static Qorvexa-generated website. It does not run the Qorvexa backend handler source as a Vercel serverless function. The backend handlers remain available for local execution through `qorvexa project-serve`. Online reservations, orders, checkout, persistent bag state, and menu administration are not connected.
