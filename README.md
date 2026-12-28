# Ember & Olive — Qorvexa Restaurant Website

A premium restaurant website built with Qorvexa application, page and backend-handler source. The Qorvexa compiler builds static browser assets, deployed through Cloudflare Pages; a Vercel configuration is also included.

## What is included

- Responsive home, menu, story and reservation-preview pages.
- Qorvexa route declarations and page components in `src/*.qvx`.
- Interactive menu bag counter and reservation form preview.
- Qorvexa backend handlers for health and menu data, runnable locally.
- Compiler-bundled browser runtime; no hand-maintained JavaScript runtime is required in this application repository.
- Vercel build configuration that installs/builds a pinned Qorvexa compiler and generates `dist/`.

## Qorvexa source map

- `src/restaurant_app.qvx` declares the application and page/API routes.
- `src/home.qvx`, `src/menu.qvx`, `src/story.qvx` and `src/reserve.qvx` define the website components.
- `src/restaurant_handlers.qvx` contains Qorvexa backend handlers.
- `src/health.qvx` and `src/menu_data.qvx` define the health and menu API handlers.

The application repository contains no hand-written JavaScript runtime. The compiler supplies its browser adapter and generates the required browser files in `dist/`.

## Build locally

Install Qorvexa using the [language repository](https://github.com/Tajudeen001-security/Qorvexa), then run:

```sh
qorvexa project-check qorvexa.project.json
qorvexa project-build-web qorvexa.project.json dist
```

Or run the same pinned compiler build used by Vercel:

```sh
bash scripts/vercel-build.sh
```

Serve the Qorvexa backend locally:

```sh
qorvexa project-serve qorvexa.project.json 127.0.0.1:3000
```

## Vercel

The repository includes `vercel.json` and `scripts/vercel-build.sh`. The deployment script builds a pinned Qorvexa compiler, runs focused compiler tests, validates this project, runs `project-build-web`, then publishes `dist/`. The compiler bundles the default browser adapter; application code remains in `.qvx` files. Browser output may contain generated JavaScript as a target artifact. See [DEPLOYMENT.md](DEPLOYMENT.md).

## Honest implementation boundary

This is an experimental Qorvexa web target demonstration, not a production restaurant ordering system. The application's source of truth is Qorvexa (`src/*.qvx`), not JavaScript. Cloudflare Pages currently publishes the static Qorvexa-generated frontend. The Qorvexa backend handlers are source-validated and can be run locally with `qorvexa project-serve`, but they are not yet adapted to Vercel serverless functions. Reservation preview and bag count are client-side demonstrations; there is no order persistence, payment, real booking submission, authentication, delivery integration or database connection. Menu prices and content are sample data. Food photography uses Unsplash URLs and requires internet access.

Before production use, add a persistent order/reservation API, serverless adapter, database, admin menu management, payment integration, privacy policy and accessibility/browser testing.


## Production preview

This Qorvexa demo is deployed through Cloudflare Pages at [ember-and-olive-qorvexa.pages.dev](https://ember-and-olive-qorvexa.pages.dev). Build details and the current deployment are recorded in [DEPLOYMENT.md](DEPLOYMENT.md).

## Repository language indicator

The application itself is authored in Qorvexa (.qvx files). GitHub currently labels this repository Shell because its language detector does not yet include Qorvexa in its built-in language catalog; the recognized source it can see is the deployment helper at scripts/vercel-build.sh. That shell script only installs the compiler, runs tests and publishes the build. It is not the application's programming language. The repository's .gitattributes file excludes that helper from the language breakdown and records the intended Qorvexa mapping; GitHub will display Qorvexa in its language statistics only after Linguist officially adds the language and extension.
