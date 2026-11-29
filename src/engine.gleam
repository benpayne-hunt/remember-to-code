//// The typing engine: pure functions over lists of graphemes. No DOM, no side effects.
//// `target` is what should be typed, `typed` is what has been typed so far.

import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

pub type Mark {
  Correct
  Wrong
  Cursor
  Upcoming
}

pub fn graphemes(text: String) -> List(String) {
  string.to_graphemes(text)
}

/// Is position `i` inside the leading whitespace of its line?
pub fn is_indent(target: List(String), i: Int) -> Bool {
  target
  |> list.take(i)
  |> list.reverse
  |> list.take_while(fn(c) { c != "\n" })
  |> list.all(fn(c) { c == " " })
}

fn at(items: List(String), i: Int) -> Option(String) {
  case items |> list.drop(i) {
    [x, ..] -> Some(x)
    [] -> None
  }
}

/// After a newline, auto-fill the leading indentation.
pub fn auto_indent(target: List(String), typed: List(String)) -> List(String) {
  let n = list.length(typed)
  case n > 0 && at(target, n) == Some(" ") && is_indent(target, n) {
    True -> auto_indent(target, list.append(typed, [" "]))
    False -> typed
  }
}

/// Remove the last typed character, undoing auto-filled indentation in one go.
pub fn backspace(target: List(String), typed: List(String)) -> List(String) {
  case list.reverse(typed) {
    [] -> []
    [_, ..rest] -> undo_indent(target, list.reverse(rest))
  }
}

fn undo_indent(target: List(String), typed: List(String)) -> List(String) {
  let n = list.length(typed)
  case list.last(typed) {
    Ok(" ") ->
      case at(target, n - 1) == Some(" ") && is_indent(target, n) {
        True -> undo_indent(target, list.take(typed, n - 1))
        False -> typed
      }
    _ -> typed
  }
}

/// Type one character. Returns the new typed text and whether it was correct,
/// or None when the whole target has already been typed.
pub fn type_char(
  target: List(String),
  typed: List(String),
  ch: String,
) -> Option(#(List(String), Bool)) {
  let n = list.length(typed)
  case at(target, n) {
    None -> None
    Some(expected) ->
      Some(#(auto_indent(target, list.append(typed, [ch])), ch == expected))
  }
}

pub fn is_complete(target: List(String), typed: List(String)) -> Bool {
  target == typed
}

/// Mark every target character for rendering.
pub fn classify(
  target: List(String),
  typed: List(String),
) -> List(#(String, Mark)) {
  do_classify(target, typed, [])
}

fn do_classify(
  target: List(String),
  typed: List(String),
  acc: List(#(String, Mark)),
) -> List(#(String, Mark)) {
  case target, typed {
    [], _ -> list.reverse(acc)
    [c, ..ct], [t, ..tt] -> {
      let mark = case c == t {
        True -> Correct
        False -> Wrong
      }
      do_classify(ct, tt, [#(c, mark), ..acc])
    }
    [c, ..ct], [] ->
      list.append(list.reverse(acc), [
        #(c, Cursor),
        ..list.map(ct, fn(x) { #(x, Upcoming) })
      ])
  }
}

/// Words per minute, counting 5 correct characters as a word. None until enough time has passed.
pub fn wpm(correct_chars: Int, elapsed_ms: Float) -> Option(Int) {
  let mins = elapsed_ms /. 60_000.0
  case mins >. 0.02 {
    True -> Some(float.round(int.to_float(correct_chars) /. 5.0 /. mins))
    False -> None
  }
}

pub fn accuracy(correct: Int, typed: Int) -> Int {
  case typed {
    0 -> 100
    _ -> float.round(int.to_float(correct) *. 100.0 /. int.to_float(typed))
  }
}
