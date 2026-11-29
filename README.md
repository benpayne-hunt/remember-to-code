# remember to code

A calming typing game for software engineers trying to remember what life was like before they became prompt engineers.
Built with [Gleam](https://gleam.run) + [Lustre](https://hexdocs.pm/lustre/), bundled with Vite, deployed on Cloudflare.

## Layout

| Path | What |
|---|---|
| `src/engine.gleam` | Typing logic (auto-indent, backspace, accuracy, wpm). Unit tested. |
| `src/app.gleam` | The Lustre app: model, update, view, routing (`/` and `/links`). |
| `src/data.gleam` | Code snippets per language and the affirmations. Add your own. |
| `src/ffi.gleam`, `src/app_ffi.mjs` | Browser APIs: storage, timers, keyboard. |
| `src/music.mjs` | Generative ambient music (Web Audio). |
| `src/style.css` | Themes and layout. |
