//// Code snippets and affirmations. Add your own!
//// Indentation after a newline is auto-filled, so write snippets naturally (spaces only).

pub type Language {
  Language(id: String, label: String, snippets: List(String))
}

pub fn languages() -> List(Language) {
  [
    Language("js", "javascript", [
      "for (let i = 0; i < items.length; i++) {
  console.log(items[i]);
}",
      "const total = prices.reduce((sum, p) => sum + p, 0);",
      "async function load(url) {
  const res = await fetch(url);
  return res.json();
}",
      "const unique = [...new Set(names)];",
      "if (!user) {
  return null;
}",
      "const sleep = (ms) => new Promise((r) => setTimeout(r, ms));",
      "export default function Button({ label }) {
  return <button>{label}</button>;
}",
      "const { id, name } = request.body;",
      "const doubled = nums.map((n) => n * 2);",
      "const evens = nums.filter((n) => n % 2 === 0);",
      "try {
  const data = JSON.parse(text);
} catch (err) {
  console.error(err);
}",
      "const user = {
  name: \"Ada\",
  admin: true,
};",
      "function debounce(fn, ms) {
  let t;
  return (...args) => {
    clearTimeout(t);
    t = setTimeout(() => fn(...args), ms);
  };
}",
      "const byId = new Map();
for (const u of users) byId.set(u.id, u);",
      "document.querySelector(\"#btn\").addEventListener(\"click\", () => {
  alert(\"hello\");
});",
      "const name = user?.profile?.name ?? \"friend\";",
      "const [first, ...rest] = words;
console.log(first, rest.length);",
      "class Counter {
  count = 0;
  inc() {
    this.count++;
  }
}",
    ]),
    Language("py", "python", [
      "for i in range(10):
    print(i)",
      "def greet(name: str) -> str:
    return f\"hello, {name}\"",
      "squares = [x * x for x in range(10) if x % 2 == 0]",
      "with open(\"notes.txt\") as f:
    lines = f.read().splitlines()",
      "class Cat:
    def __init__(self, name):
        self.name = name",
      "try:
    risky()
except ValueError as e:
    print(e)",
      "counts = {}
for w in words:
    counts[w] = counts.get(w, 0) + 1",
      "def fib(n):
    a, b = 0, 1
    for _ in range(n):
        a, b = b, a + b
    return a",
      "import json
data = json.loads(text)
print(data[\"name\"])",
      "names = [\"ada\", \"grace\", \"linus\"]
upper = [n.upper() for n in names]",
      "@dataclass
class Point:
    x: float
    y: float",
      "while True:
    line = input(\"> \")
    if line == \"quit\":
        break",
      "from collections import Counter
top = Counter(words).most_common(3)",
      "def is_palindrome(s):
    return s == s[::-1]",
      "scores = {\"ada\": 10, \"bob\": 7}
best = max(scores, key=scores.get)",
      "users = sorted(users, key=lambda u: u[\"age\"])",
      "if __name__ == \"__main__\":
    main()",
    ]),
    Language("go", "go", [
      "for i := 0; i < 5; i++ {
  fmt.Println(i)
}",
      "func add(a, b int) int {
  return a + b
}",
      "if err != nil {
  return err
}",
      "go func() {
  ch <- compute()
}()",
      "type User struct {
  Name string
  Age  int
}",
      "func main() {
  fmt.Println(\"hello, world\")
}",
      "nums := []int{1, 2, 3}
nums = append(nums, 4)",
      "for i, v := range items {
  fmt.Println(i, v)
}",
      "m := map[string]int{\"a\": 1}
if v, ok := m[\"a\"]; ok {
  fmt.Println(v)
}",
      "defer file.Close()",
      "switch day {
case \"sat\", \"sun\":
  fmt.Println(\"weekend\")
default:
  fmt.Println(\"weekday\")
}",
      "func (u User) Greet() string {
  return \"hi, \" + u.Name
}",
      "var wg sync.WaitGroup
wg.Add(1)
go func() {
  defer wg.Done()
  work()
}()
wg.Wait()",
      "resp, err := http.Get(url)
if err != nil {
  log.Fatal(err)
}",
      "type Shape interface {
  Area() float64
}",
    ]),
    Language("rust", "rust", [
      "for n in 0..5 {
    println!(\"{}\", n);
}",
      "fn main() {
    let x = 42;
    println!(\"{x}\");
}",
      "let doubled: Vec<i32> = v.iter().map(|x| x * 2).collect();",
      "match opt {
    Some(v) => v,
    None => 0,
}",
      "#[derive(Debug, Clone)]
struct Point {
    x: f64,
    y: f64,
}",
      "let mut count = 0;
count += 1;
println!(\"{count}\");",
      "fn square(n: i32) -> i32 {
    n * n
}",
      "let names = vec![\"ada\", \"grace\"];
for name in &names {
    println!(\"{name}\");
}",
      "enum Shape {
    Circle(f64),
    Square(f64),
}",
      "impl Point {
    fn new(x: f64, y: f64) -> Self {
        Self { x, y }
    }
}",
      "let s = String::from(\"hello\");
let n = s.len();",
      "if let Some(x) = maybe {
    println!(\"got {x}\");
}",
      "fn read() -> Result<String, std::io::Error> {
    std::fs::read_to_string(\"notes.txt\")
}",
      "let total: i32 = nums.iter().sum();",
      "use std::collections::HashMap;
let mut map = HashMap::new();
map.insert(\"a\", 1);",
    ]),
    Language("sql", "sql", [
      "SELECT name, email
FROM users
WHERE active = true;",
      "SELECT COUNT(*) FROM orders GROUP BY status;",
      "UPDATE tasks SET done = true WHERE id = 7;",
      "CREATE INDEX idx_users_email ON users (email);",
      "SELECT * FROM users
ORDER BY created_at DESC
LIMIT 10;",
      "INSERT INTO tasks (title, done)
VALUES ('write code', false);",
      "SELECT u.name, o.total
FROM users u
JOIN orders o ON o.user_id = u.id;",
      "DELETE FROM sessions
WHERE expires_at < NOW();",
      "SELECT status, COUNT(*)
FROM orders
GROUP BY status
HAVING COUNT(*) > 5;",
      "CREATE TABLE notes (
  id INTEGER PRIMARY KEY,
  body TEXT NOT NULL
);",
      "SELECT DISTINCT country FROM customers;",
      "ALTER TABLE users ADD COLUMN bio TEXT;",
      "SELECT AVG(price) FROM products WHERE in_stock = true;",
      "SELECT name FROM users WHERE email LIKE '%@example.com';",
    ]),
    Language("c", "c", [
      "#include <stdio.h>

int main(void) {
    printf(\"hello, world\\n\");
    return 0;
}",
      "for (int i = 0; i < 5; i++) {
    printf(\"%d\\n\", i);
}",
      "int add(int a, int b) {
    return a + b;
}",
      "typedef struct {
    int x;
    int y;
} Point;",
      "char *s = malloc(64);
if (s == NULL) {
    return 1;
}",
      "while (*p != '\\0') {
    p++;
}",
      "int nums[] = {1, 2, 3, 4};
int n = sizeof(nums) / sizeof(nums[0]);",
      "FILE *f = fopen(\"notes.txt\", \"r\");
if (f) {
    fclose(f);
}",
      "void swap(int *a, int *b) {
    int t = *a;
    *a = *b;
    *b = t;
}",
      "#define MAX(a, b) ((a) > (b) ? (a) : (b))",
      "switch (c) {
    case 'a':
        puts(\"a\");
        break;
    default:
        break;
}",
      "free(buf);
buf = NULL;",
      "size_t len = strlen(name);",
      "enum Color { RED, GREEN, BLUE };",
    ]),
    Language("zig", "zig", [
      "const std = @import(\"std\");",
      "pub fn main() void {
    std.debug.print(\"hello, world\\n\", .{});
}",
      "fn add(a: i32, b: i32) i32 {
    return a + b;
}",
      "var count: u32 = 0;
count += 1;",
      "for (items) |item| {
    std.debug.print(\"{}\\n\", .{item});
}",
      "const Point = struct {
    x: f32,
    y: f32,
};",
      "while (i < 10) : (i += 1) {
    sum += i;
}",
      "const maybe: ?i32 = null;
if (maybe) |v| {
    std.debug.print(\"{}\\n\", .{v});
}",
      "fn run() !void {
    try doThing();
}",
      "defer allocator.free(buf);",
      "const nums = [_]i32{ 1, 2, 3 };",
      "const Color = enum { red, green, blue };",
      "test \"addition works\" {
    try std.testing.expect(add(2, 3) == 5);
}",
      "switch (n) {
    0 => std.debug.print(\"zero\\n\", .{}),
    else => {},
}",
    ]),
    Language("gleam", "gleam", [
      "import gleam/io",
      "pub fn main() {
  io.println(\"hello, world\")
}",
      "pub fn add(a: Int, b: Int) -> Int {
  a + b
}",
      "let doubled = list.map(nums, fn(n) { n * 2 })",
      "case result {
  Ok(value) -> value
  Error(_) -> 0
}",
      "pub type Shape {
  Circle(radius: Float)
  Square(side: Float)
}",
      "let total = nums |> list.fold(0, fn(acc, n) { acc + n })",
      "pub type User {
  User(name: String, age: Int)
}",
      "let greeting = \"hello, \" <> name",
      "import gleam/list",
      "let assert Ok(n) = int.parse(\"42\")",
      "pub fn fib(n: Int) -> Int {
  case n {
    0 | 1 -> n
    _ -> fib(n - 1) + fib(n - 2)
  }
}",
      "let evens = list.filter(nums, fn(n) { n % 2 == 0 })",
      "use value <- result.try(parse(text))",
    ]),
  ]
}

pub fn affirmations() -> List(String) {
  [
    "I do remember how to actually code.",
    "I do know what a for loop is, no prompt required.",
    "I can write a function without asking Claude first.",
    "My fingers still know the syntax. Impressive, honestly.",
    "I read the error message myself, like a pioneer.",
    "I do not need an agent to rename a variable.",
    "I wrote this by hand. Yes, with my own hands.",
    "I can center a div without a 40-step plan.",
    "Tab-complete is a tool, not a personality.",
    "I understood the diff before I approved it.",
    "I can debug without typing 'fix it' and hoping.",
    "Somewhere in here is a real engineer, and it is me.",
    "I remember semicolons. They remember me.",
    "I can still do this without the 'thinking...' spinner.",
    "I wrote the regex and I know what it does. Terrifying.",
    "I can explain my own code. Wild.",
    "I did not need a subagent for a two-line change.",
    "My brain is still a perfectly good compiler. Mostly.",
    "I once shipped code before it was cool to not write it.",
    "I can read a stack trace the old-fashioned way: slowly and angrily.",
    "I know what 'git rebase' does. Please clap.",
    "Typing this out is basically a workout. I am getting stronger.",
    "I remember Stack Overflow. Those were the days.",
    "I am the senior engineer I keep asking the AI to be.",
    "I can write a SQL join from memory. Allegedly.",
    "I do not need to paste this into a chat window to understand it.",
    "I will not ask Claude to add a console.log. I will type it myself.",
    "Look at me, solving problems like it is 2021.",
  ]
}
