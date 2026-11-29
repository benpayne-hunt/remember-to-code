# remember to code

A calm typing game for software engineers. Mostly code. Sometimes, kindness.
Built with [Gleam](https://gleam.run) + [Lustre](https://hexdocs.pm/lustre/), bundled with Vite, deployed on Cloudflare.

## Layout

| Path | What |
|---|---|
| `src/engine.gleam` | Pure typing logic (auto-indent, backspace, accuracy, wpm). Unit tested. |
| `src/app.gleam` | The Lustre app: model, update, view, routing (`/` and `/links`). |
| `src/data.gleam` | Code snippets per language and the affirmations. Add your own. |
| `src/ffi.gleam`, `src/app_ffi.mjs` | Browser APIs: storage, timers, keyboard. |
| `src/music.mjs` | Generative ambient music (Web Audio). |
| `src/style.css` | Themes and layout. |

## Develop

Needs [Gleam](https://gleam.run/install/) on your PATH (the JavaScript target; Erlang is not required) and Node.

```sh
npm install
npm run dev      # vite dev server
npm test         # gleam test (engine unit tests)
npm run build    # outputs ./dist
```

## Deploy (Cloudflare Workers with static assets)

`wrangler.jsonc` serves `./dist` and falls back to `index.html` so `/links` works.

- **Workers Builds / Pages (git-connected):** build command `sh scripts/cf-build.sh`, output directory `dist`.
  The script installs a pinned, checksum-verified Gleam first.
- **Manual:** `npm run build && npx wrangler deploy`.

Then add `remembertocode.online` as a custom domain on the Worker/Pages project.
