import engine.{Correct, Cursor, Upcoming, Wrong}
import gleam/option.{None, Some}
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

const code = "if x {\n  go()\n}"

pub fn indent_is_auto_filled_after_newline_test() {
  let target = engine.graphemes(code)
  let typed = engine.graphemes("if x {")
  let assert Some(#(typed, True)) = engine.type_char(target, typed, "\n")
  // the two indent spaces are free
  assert typed == engine.graphemes("if x {\n  ")
}

pub fn backspace_removes_auto_indent_in_one_go_test() {
  let target = engine.graphemes(code)
  let typed = engine.graphemes("if x {\n  ")
  // indent goes in one press, the newline itself stays for the next press
  let typed = engine.backspace(target, typed)
  assert typed == engine.graphemes("if x {\n")
  assert engine.backspace(target, typed) == engine.graphemes("if x {")
}

pub fn backspace_on_empty_is_empty_test() {
  assert engine.backspace(engine.graphemes("abc"), []) == []
}

pub fn wrong_char_is_flagged_test() {
  let target = engine.graphemes("abc")
  let assert Some(#(_, correct)) = engine.type_char(target, [], "x")
  assert correct == False
}

pub fn cannot_type_past_the_end_test() {
  let target = engine.graphemes("ab")
  assert engine.type_char(target, engine.graphemes("ab"), "c") == None
}

pub fn only_exact_match_completes_test() {
  let target = engine.graphemes("ab")
  assert engine.is_complete(target, engine.graphemes("ab"))
  assert !engine.is_complete(target, engine.graphemes("ax"))
}

pub fn classify_marks_each_char_test() {
  let marks = engine.classify(engine.graphemes("abc"), engine.graphemes("ax"))
  assert marks == [#("a", Correct), #("b", Wrong), #("c", Cursor)]
  let fresh = engine.classify(engine.graphemes("ab"), [])
  assert fresh == [#("a", Cursor), #("b", Upcoming)]
}

pub fn wpm_waits_for_enough_time_test() {
  assert engine.wpm(50, 100.0) == None
  // 50 correct chars = 10 words in one minute
  assert engine.wpm(50, 60_000.0) == Some(10)
}

pub fn accuracy_test() {
  assert engine.accuracy(0, 0) == 100
  assert engine.accuracy(86, 100) == 86
}
