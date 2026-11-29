//// remember to code: a calm typing game for software engineers. Mostly code. Sometimes, kindness.
//// A Lustre (Model-View-Update) app; the typing rules live in `engine`, browser APIs behind `ffi`.

import data
import engine.{Correct, Cursor, Wrong}
import ffi
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import gleam/uri.{type Uri}
import lustre
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import modem

// ---- configuration ---------------------------------------------------------------------------

const coffee_url = "https://buymeacoffee.com/benpaynehunt"

/// The coffee card appears every this many completed snippets/affirmations in a visit,
/// cycling through the messages below. Clicking through stops it for good.
const coffee_every = 10

const coffee_messages = [
  "Enjoying the sensation of coding again? Why not buy me a coffee?",
  "You've been here a long while. Why not buy me a coffee?",
  "Still going? That's a lot of typing. A coffee would be lovely.",
  "Your fingers remember how to code. Mine run on coffee.",
  "No ads, no accounts. Just coffee, if you fancy it.",
  "This is going well. Keep it up, and maybe buy me a coffee?",
]

const themes = ["dusk", "forest", "ocean", "paper"]

const toast_messages = [
  "you did that.", "noted. believed.", "yes. exactly that.",
  "carry that with you.", "good. keep going.",
]

// ---- model -----------------------------------------------------------------------------------

type Route {
  Home
  Links
  Stack
}

type Kind {
  Code
  Aff
}

type Item {
  Item(kind: Kind, text: String)
}

/// Decides what comes next: how many code snippets until the next affirmation, plus recent repeats to avoid.
type Gen {
  Gen(until_aff: Int, recent_aff: List(String), last_code: String)
}

type Model {
  Model(
    route: Route,
    // preferences
    lang: String,
    theme: String,
    volume: Int,
    music_on: Bool,
    music_armed: Bool,
    // progress
    kind_count: Int,
    done: Int,
    correct_total: Int,
    typed_total: Int,
    start_time: Option(Float),
    last_key: Float,
    wpm: Int,
    acc: Int,
    // current item
    gen: Gen,
    queue: List(Item),
    current: Item,
    target: List(String),
    typed: List(String),
    locked: Bool,
    fading: Bool,
    hint_gone: Bool,
    // overlays
    toast_text: String,
    toast_visible: Bool,
    // index into coffee_messages when the card is showing
    coffee: Option(Int),
  )
}

type Msg {
  RouteChanged(Route)
  KeyPressed(String)
  Finish
  Advance
  HideToast
  Tick
  ThemeChanged(String)
  LangChanged(String)
  MusicToggled
  VolumeChanged(String)
  CoffeeClosed
  CoffeeClicked
}

// ---- generating items ------------------------------------------------------------------------

/// 1-4 code snippets between affirmations: an affirmation lands every 2nd to every 5th item.
fn roll_gap() -> Int {
  1 + int.random(4)
}

fn pick(items: List(a)) -> a {
  let assert [x, ..] = list.drop(items, int.random(list.length(items)))
  x
}

fn pick_avoiding(
  pool: List(String),
  avoid: List(String),
  tries: Int,
) -> String {
  let x = pick(pool)
  case list.contains(avoid, x) && tries > 0 && list.length(pool) > 1 {
    True -> pick_avoiding(pool, avoid, tries - 1)
    False -> x
  }
}

fn snippet_pool(lang: String) -> List(String) {
  let langs = data.languages()
  let all = list.flat_map(langs, fn(l) { l.snippets })
  case list.find(langs, fn(l) { l.id == lang }) {
    Ok(l) -> l.snippets
    Error(_) -> all
  }
}

fn generate(gen: Gen, lang: String) -> #(Item, Gen) {
  case gen.until_aff {
    0 -> {
      let a = pick_avoiding(data.affirmations(), gen.recent_aff, 20)
      let recent = list.take([a, ..gen.recent_aff], 8)
      #(
        Item(Aff, a),
        Gen(until_aff: roll_gap(), recent_aff: recent, last_code: gen.last_code),
      )
    }
    n -> {
      let s = pick_avoiding(snippet_pool(lang), [gen.last_code], 10)
      #(Item(Code, s), Gen(..gen, until_aff: n - 1, last_code: s))
    }
  }
}

fn fill(queue: List(Item), gen: Gen, lang: String) -> #(List(Item), Gen) {
  case list.length(queue) < 2 {
    False -> #(queue, gen)
    True -> {
      let #(item, gen) = generate(gen, lang)
      fill(list.append(queue, [item]), gen, lang)
    }
  }
}

/// Move on to the next item in the queue.
fn load(model: Model) -> Model {
  let #(queue, gen) = fill(model.queue, model.gen, model.lang)
  let assert [current, ..rest] = queue
  let #(queue, gen) = fill(rest, gen, model.lang)
  Model(
    ..model,
    gen:,
    queue:,
    current:,
    target: engine.graphemes(current.text),
    typed: [],
    locked: False,
    fading: False,
  )
}

// ---- init ------------------------------------------------------------------------------------

fn route_from_uri(u: Uri) -> Route {
  case uri.path_segments(u.path) {
    ["links"] -> Links
    ["stack"] -> Stack
    _ -> Home
  }
}

fn init(_) -> #(Model, Effect(Msg)) {
  let theme = ffi.get_string("theme", "dusk")
  let volume = ffi.get_int("vol", 60)
  let music_pref = ffi.get_bool("music", True)
  let route = case modem.initial_uri() {
    Ok(u) -> route_from_uri(u)
    Error(_) -> Home
  }
  ffi.set_body_theme(theme)
  ffi.music_set_volume(int.to_float(volume) /. 100.0)
  set_page_title(route)

  let model =
    Model(
      route:,
      lang: ffi.get_string("lang", "all"),
      theme:,
      volume:,
      music_on: False,
      // music is on by default (unless the visitor turned it off), but browsers block autoplay,
      // so it starts on the first keypress
      music_armed: music_pref,
      kind_count: ffi.get_int("kind", 0),
      done: 0,
      correct_total: 0,
      typed_total: 0,
      start_time: None,
      last_key: ffi.now(),
      wpm: 0,
      acc: 100,
      gen: Gen(until_aff: roll_gap(), recent_aff: [], last_code: ""),
      queue: [],
      current: Item(Code, ""),
      target: [],
      typed: [],
      locked: False,
      fading: False,
      hint_gone: False,
      toast_text: "",
      toast_visible: False,
      coffee: None,
    )
    |> load

  #(
    model,
    effect.batch([
      modem.init(fn(u) { RouteChanged(route_from_uri(u)) }),
      effect.from(fn(dispatch) {
        ffi.listen_keys(fn(key) { dispatch(KeyPressed(key)) })
      }),
      every(2000, Tick),
      focus_stage(),
    ]),
  )
}

fn set_page_title(route: Route) -> Nil {
  case route {
    Home ->
      ffi.set_title("remember to code · typing practice with affirmations")
    Links -> ffi.set_title("links · remember to code")
    Stack -> ffi.set_title("stack · remember to code")
  }
}

// ---- effects ---------------------------------------------------------------------------------

fn after(ms: Int, msg: Msg) -> Effect(Msg) {
  effect.from(fn(dispatch) { ffi.set_timer(ms, fn() { dispatch(msg) }) })
}

fn every(ms: Int, msg: Msg) -> Effect(Msg) {
  effect.from(fn(dispatch) { ffi.set_repeating(ms, fn() { dispatch(msg) }) })
}

fn focus_stage() -> Effect(Msg) {
  effect.from(fn(_) { ffi.focus_stage() })
}

// ---- update ----------------------------------------------------------------------------------

fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    RouteChanged(route) -> {
      set_page_title(route)
      #(Model(..model, route:), case route {
        Home -> focus_stage()
        _ -> effect.none()
      })
    }

    KeyPressed(key) ->
      case model.route {
        Home -> handle_key(model, key)
        _ -> #(model, effect.none())
      }

    Finish -> finish(model)

    Advance -> #(load(model), effect.none())

    HideToast -> #(Model(..model, toast_visible: False), effect.none())

    // the wpm window resets after idle so it reflects current flow
    Tick ->
      case model.start_time {
        Some(_) ->
          case ffi.now() -. model.last_key >. 8000.0 {
            True -> #(
              Model(..model, start_time: None, correct_total: 0, typed_total: 0),
              effect.none(),
            )
            False -> #(model, effect.none())
          }
        None -> #(model, effect.none())
      }

    ThemeChanged(theme) -> {
      ffi.set_body_theme(theme)
      ffi.set_string("theme", theme)
      #(Model(..model, theme:), focus_stage())
    }

    LangChanged(lang) -> {
      ffi.set_string("lang", lang)
      #(load(Model(..model, lang:, queue: [])), focus_stage())
    }

    MusicToggled -> {
      let on = !ffi.music_playing()
      case on {
        True -> ffi.music_start()
        False -> ffi.music_stop()
      }
      ffi.set_bool("music", on)
      #(Model(..model, music_on: on, music_armed: False), focus_stage())
    }

    VolumeChanged(v) -> {
      let volume = case int.parse(v) {
        Ok(n) -> n
        Error(_) -> model.volume
      }
      ffi.set_int("vol", volume)
      ffi.music_set_volume(int.to_float(volume) /. 100.0)
      #(Model(..model, volume:), effect.none())
    }

    // dismissing just closes it; the next one arrives after another few items
    CoffeeClosed -> #(Model(..model, coffee: None), focus_stage())

    // someone who has clicked through is never asked again
    CoffeeClicked -> {
      ffi.set_bool("coffee_clicked", True)
      #(Model(..model, coffee: None), focus_stage())
    }
  }
}

fn handle_key(model: Model, key: String) -> #(Model, Effect(Msg)) {
  let t = ffi.now()

  // a keypress is the user gesture browsers need before audio can start
  let model = case model.music_armed {
    True -> {
      ffi.music_start()
      Model(..model, music_armed: False, music_on: True)
    }
    False -> model
  }
  let model = Model(..model, last_key: t)

  case key {
    "Escape" -> #(load(model), effect.none())
    _ if model.locked -> #(model, effect.none())
    "Backspace" -> #(
      Model(..model, typed: engine.backspace(model.target, model.typed)),
      effect.none(),
    )
    "Tab" -> #(model, effect.none())
    _ -> {
      let ch = case key {
        "Enter" -> "\n"
        other -> other
      }
      type_char(model, ch, t)
    }
  }
}

fn type_char(model: Model, ch: String, t: Float) -> #(Model, Effect(Msg)) {
  let model = case model.start_time {
    None -> Model(..model, start_time: Some(t), hint_gone: True)
    Some(_) -> model
  }
  case engine.type_char(model.target, model.typed, ch) {
    None -> #(model, effect.none())
    Some(#(typed, was_correct)) -> {
      let model =
        Model(
          ..model,
          typed:,
          typed_total: model.typed_total + 1,
          correct_total: case was_correct {
            True -> model.correct_total + 1
            False -> model.correct_total
          },
        )
        |> update_stats(t)
      // only an exact match moves on; mistakes stay put so they can be backspaced
      case engine.is_complete(model.target, model.typed) {
        True -> #(Model(..model, locked: True), after(120, Finish))
        False -> #(model, effect.none())
      }
    }
  }
}

fn update_stats(model: Model, t: Float) -> Model {
  let wpm = case model.start_time {
    Some(start) ->
      case engine.wpm(model.correct_total, t -. start) {
        Some(w) -> w
        None -> model.wpm
      }
    None -> model.wpm
  }
  Model(
    ..model,
    wpm:,
    acc: engine.accuracy(model.correct_total, model.typed_total),
  )
}

/// Which coffee message (if any) should be showing after this item is done.
fn next_coffee(model: Model) -> Option(Int) {
  let on_a_milestone = model.done > 0 && model.done % coffee_every == 0
  case on_a_milestone && !ffi.get_bool("coffee_clicked", False) {
    True ->
      Some({ model.done / coffee_every - 1 } % list.length(coffee_messages))
    False -> model.coffee
  }
}

fn finish(model: Model) -> #(Model, Effect(Msg)) {
  let model = Model(..model, done: model.done + 1)
  let is_aff = model.current.kind == Aff

  let #(model, toast_fx) = case is_aff {
    True -> {
      let kind_count = model.kind_count + 1
      ffi.set_int("kind", kind_count)
      ffi.music_chime()
      #(
        Model(
          ..model,
          kind_count:,
          toast_text: pick(toast_messages),
          toast_visible: True,
        ),
        after(2400, HideToast),
      )
    }
    False -> #(model, effect.none())
  }

  #(
    Model(..model, fading: True, coffee: next_coffee(model)),
    effect.batch([
      toast_fx,
      after(
        case is_aff {
          True -> 900
          False -> 250
        },
        Advance,
      ),
    ]),
  )
}

// ---- view ------------------------------------------------------------------------------------

fn view(model: Model) -> Element(Msg) {
  element.fragment([
    html.div([attribute.class("glow")], []),
    header(model),
    case model.route {
      Home -> home(model)
      Links -> links()
      Stack -> stack()
    },
    case model.route, model.coffee {
      Home, Some(index) -> coffee_card(index)
      _, _ -> element.none()
    },
    footer(model.route),
  ])
}

fn header(model: Model) -> Element(Msg) {
  case model.route {
    Home ->
      html.header([], [
        brand(Home),
        html.div([attribute.class("controls")], [
          html.label([attribute.class("ctl"), attribute.title("Theme")], [
            html.select(
              [attribute.id("theme"), event.on_change(ThemeChanged)],
              list.map(themes, fn(t) {
                html.option(
                  [attribute.value(t), attribute.selected(t == model.theme)],
                  t,
                )
              }),
            ),
          ]),
          html.label([attribute.class("ctl"), attribute.title("Language")], [
            html.select([attribute.id("lang"), event.on_change(LangChanged)], [
              html.option(
                [
                  attribute.value("all"),
                  attribute.selected(model.lang == "all"),
                ],
                "all languages",
              ),
              ..list.map(data.languages(), fn(l) {
                html.option(
                  [
                    attribute.value(l.id),
                    attribute.selected(l.id == model.lang),
                  ],
                  l.label,
                )
              })
            ]),
          ]),
          html.button(
            [
              attribute.id("music"),
              attribute.class("ctl"),
              attribute.aria_pressed(bool_string(model.music_on)),
              event.on_click(MusicToggled),
            ],
            [
              html.text(case model.music_armed, model.music_on {
                True, _ -> "♪ press a key"
                False, True -> "♪ music on"
                False, False -> "♪ music off"
              }),
            ],
          ),
          html.input([
            attribute.id("vol"),
            attribute.type_("range"),
            attribute.min("0"),
            attribute.max("100"),
            attribute.value(int.to_string(model.volume)),
            attribute.title("Volume"),
            attribute.aria_label("Volume"),
            event.on_input(VolumeChanged),
          ]),
        ]),
      ])
    _ -> html.header([], [brand(model.route)])
  }
}

fn bool_string(b: Bool) -> String {
  case b {
    True -> "true"
    False -> "false"
  }
}

fn brand(route: Route) -> Element(Msg) {
  let inner = [html.text("remember to "), html.span([], [html.text("code")])]
  case route {
    Home -> html.div([attribute.class("brand")], inner)
    _ ->
      html.a(
        [
          attribute.class("brand"),
          attribute.href("/"),
          attribute.style("text-decoration", "none"),
        ],
        inner,
      )
  }
}

fn stat(extra_class: String, value: Int, label: String) -> Element(Msg) {
  html.div([attribute.class(extra_class)], [
    html.b([], [html.text(int.to_string(value))]),
    html.span([], [html.text(label)]),
  ])
}

fn home(model: Model) -> Element(Msg) {
  let is_aff = model.current.kind == Aff
  html.main([], [
    html.div([attribute.class("stats"), attribute.aria_live("off")], [
      stat("", model.wpm, "wpm"),
      stat("", model.acc, "% acc"),
      stat("", model.done, "snippets"),
      stat("aff-stat", model.kind_count, "kind words"),
    ]),
    html.div(
      [
        attribute.class("tag"),
        attribute.classes([#("aff", is_aff)]),
      ],
      [
        html.text(case is_aff {
          True -> "affirmation"
          False -> "code"
        }),
      ],
    ),
    html.div(
      [attribute.id("stage"), attribute.class("stage"), attribute.tabindex(0)],
      [
        html.div(
          [
            attribute.id("text"),
            attribute.classes([
              #("text", True),
              #("aff", is_aff),
              #("fade", model.fading),
            ]),
          ],
          list.map(engine.classify(model.target, model.typed), char_span),
        ),
        html.div(
          [attribute.classes([#("hint", True), #("gone", model.hint_gone)])],
          [html.text("start typing…")],
        ),
      ],
    ),
    html.div([attribute.class("next")], [html.text(next_preview(model.queue))]),
    html.div(
      [
        attribute.id("toast"),
        attribute.classes([#("toast", True), #("show", model.toast_visible)]),
      ],
      [html.text(model.toast_text)],
    ),
  ])
}

fn char_span(c: #(String, engine.Mark)) -> Element(Msg) {
  let #(ch, mark) = c
  html.span(
    [
      attribute.classes([
        #("ch", True),
        #("ok", mark == Correct),
        #("bad", mark == Wrong),
        #("cur", mark == Cursor),
        #("nl", mark == Wrong && ch == "\n"),
      ]),
    ],
    [html.text(ch)],
  )
}

fn next_preview(queue: List(Item)) -> String {
  case queue {
    [Item(Aff, _), ..] -> "next: something kind ♡"
    [Item(Code, text), ..] ->
      case string.split(text, "\n") {
        [first, ..] -> "next: " <> first
        [] -> ""
      }
    [] -> ""
  }
}

fn coffee_message(index: Int) -> String {
  case list.drop(coffee_messages, index) {
    [message, ..] -> message
    [] -> "Why not buy me a coffee?"
  }
}

fn coffee_card(index: Int) -> Element(Msg) {
  html.aside([attribute.class("coffee")], [
    html.button(
      [
        attribute.class("coffee-x"),
        attribute.aria_label("Dismiss"),
        event.on_click(CoffeeClosed),
      ],
      [html.text("×")],
    ),
    html.p([], [
      html.text(coffee_message(index)),
    ]),
    html.a(
      [
        attribute.class("coffee-link"),
        attribute.href(coffee_url),
        attribute.target("_blank"),
        attribute.rel("noopener"),
        event.on_click(CoffeeClicked),
      ],
      [html.text("☕️ buy me a coffee")],
    ),
  ])
}

fn footer(route: Route) -> Element(Msg) {
  html.footer([], [
    case route {
      Home ->
        html.span([], [
          html.kbd([], [html.text("esc")]),
          html.text(" skip"),
        ])
      _ ->
        html.span([], [
          html.a([attribute.href("/")], [html.text("← back to typing")]),
        ])
    },
    case route {
      Home ->
        html.span([], [
          html.kbd([], [html.text("enter")]),
          html.text(" new line (indent is free)"),
        ])
      _ -> element.none()
    },
    case route {
      Home ->
        html.span([attribute.class("credit")], [
          html.text("made by "),
          external("https://benpaynehunt.co.uk", [html.text("Ben")]),
          html.text(" · "),
          html.a([attribute.href("/links")], [html.text("links")]),
          html.text(" · "),
          html.a([attribute.href("/stack")], [html.text("stack")]),
        ])
      Links ->
        html.span([attribute.class("credit")], [
          html.a([attribute.href("/stack")], [html.text("how it's built")]),
        ])
      Stack ->
        html.span([attribute.class("credit")], [
          html.a([attribute.href("/links")], [html.text("links")]),
        ])
    },
  ])
}

fn external(href: String, children: List(Element(Msg))) -> Element(Msg) {
  html.a(
    [
      attribute.href(href),
      attribute.target("_blank"),
      attribute.rel("noopener"),
    ],
    children,
  )
}

fn link_card(
  href: String,
  title: String,
  note: String,
  extra: List(Attribute(Msg)),
) -> Element(Msg) {
  html.a(
    [
      attribute.class("l"),
      attribute.href(href),
      attribute.target("_blank"),
      attribute.rel("noopener"),
      ..extra
    ],
    [html.text(title), html.small([], [html.text(note)])],
  )
}

fn copy(text: String) -> Element(Msg) {
  html.p([attribute.class("copy")], [html.text(text)])
}

fn stack() -> Element(Msg) {
  html.main([attribute.class("links")], [
    html.h1([], [html.text("stack")]),
    html.p([attribute.class("sub")], [
      html.text("how remember to code is built. it's all open source."),
    ]),
    html.h2([], [html.text("source")]),
    link_card(
      "https://github.com/benpayne-hunt/remember-to-code",
      "view the code on GitHub",
      "benpayne-hunt/remember-to-code · public",
      [attribute.class("accent-l")],
    ),
    html.h2([], [html.text("built with")]),
    link_card(
      "https://gleam.run",
      "Gleam",
      "a typed functional language. It compiles to JavaScript here, and all the app logic is written in it.",
      [],
    ),
    link_card(
      "https://hexdocs.pm/lustre/",
      "Lustre",
      "Gleam's web framework, in the Elm style: one model, one update function, one view.",
      [],
    ),
    link_card(
      "https://vite.dev",
      "Vite",
      "bundles the compiled Gleam into a few static files.",
      [],
    ),
    link_card(
      "https://developer.mozilla.org/docs/Web/API/Web_Audio_API",
      "Web Audio API",
      "the music is generated live in your browser: soft pads, sparse bells and a reverb. No audio files.",
      [],
    ),
    link_card(
      "https://developers.cloudflare.com/workers/static-assets/",
      "Cloudflare Workers",
      "serves the static site, with DNS and HTTPS on the domain.",
      [],
    ),
    html.h2([], [html.text("how it works")]),
    copy(
      "The typing rules (auto-indent, backspace, accuracy, words per minute) are pure Gleam functions with unit tests. The page only draws what they return.",
    ),
    copy(
      "An affirmation turns up every second to fifth item, picked at random. You can only move on once what you've typed matches exactly.",
    ),
    copy(
      "There's no backend or account. Your theme, language, volume and kind-words count are saved in your own browser.",
    ),
  ])
}

fn links() -> Element(Msg) {
  html.main([attribute.class("links")], [
    html.h1([], [html.text("links")]),
    html.p([attribute.class("sub")], [
      html.text("thanks for stopping by."),
    ]),
    html.h2([], [html.text("support")]),
    link_card(
      coffee_url,
      "☕️ buy me a coffee",
      "if this made coding feel good again",
      [attribute.class("coffee-l")],
    ),
    html.h2([], [html.text("find me")]),
    link_card("https://benpaynehunt.co.uk", "website", "benpaynehunt.co.uk", []),
    link_card(
      "https://github.com/benpayne-hunt",
      "GitHub",
      "@benpayne-hunt",
      [],
    ),
    link_card(
      "https://www.youtube.com/@CodemanBen",
      "YouTube",
      "@CodemanBen",
      [],
    ),
    link_card(
      "https://www.linkedin.com/in/benjamin-payne-hunt/",
      "LinkedIn",
      "benjamin-payne-hunt",
      [],
    ),
    html.h2([], [html.text("worth a read")]),
    link_card(
      "https://gist.github.com/dexhorthy/4cc96f01be5b1208519e75dad250a948",
      "The No AI Slop Manifesto",
      "Sign this - written by the speakers and attendees of AIE Code Summit 2026",
      [],
    ),
  ])
}

// ---- entry point -----------------------------------------------------------------------------

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
