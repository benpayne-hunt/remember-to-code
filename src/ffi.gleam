//// Foreign functions: the browser APIs the Gleam app leans on (storage, timers, keyboard, Web Audio).

@external(javascript, "./app_ffi.mjs", "getString")
pub fn get_string(key: String, default: String) -> String

@external(javascript, "./app_ffi.mjs", "getInt")
pub fn get_int(key: String, default: Int) -> Int

@external(javascript, "./app_ffi.mjs", "getBool")
pub fn get_bool(key: String, default: Bool) -> Bool

@external(javascript, "./app_ffi.mjs", "setString")
pub fn set_string(key: String, value: String) -> Nil

@external(javascript, "./app_ffi.mjs", "setInt")
pub fn set_int(key: String, value: Int) -> Nil

@external(javascript, "./app_ffi.mjs", "setBool")
pub fn set_bool(key: String, value: Bool) -> Nil

@external(javascript, "./app_ffi.mjs", "now")
pub fn now() -> Float

@external(javascript, "./app_ffi.mjs", "setTimer")
pub fn set_timer(ms: Int, f: fn() -> Nil) -> Nil

@external(javascript, "./app_ffi.mjs", "setRepeating")
pub fn set_repeating(ms: Int, f: fn() -> Nil) -> Nil

@external(javascript, "./app_ffi.mjs", "setBodyTheme")
pub fn set_body_theme(theme: String) -> Nil

@external(javascript, "./app_ffi.mjs", "setTitle")
pub fn set_title(title: String) -> Nil

@external(javascript, "./app_ffi.mjs", "focusStage")
pub fn focus_stage() -> Nil

@external(javascript, "./app_ffi.mjs", "listenKeys")
pub fn listen_keys(f: fn(String) -> Nil) -> Nil

@external(javascript, "./app_ffi.mjs", "musicPlaying")
pub fn music_playing() -> Bool

@external(javascript, "./app_ffi.mjs", "musicStart")
pub fn music_start() -> Nil

@external(javascript, "./app_ffi.mjs", "musicStop")
pub fn music_stop() -> Nil

@external(javascript, "./app_ffi.mjs", "musicSetVolume")
pub fn music_set_volume(volume: Float) -> Nil

@external(javascript, "./app_ffi.mjs", "musicChime")
pub fn music_chime() -> Nil
