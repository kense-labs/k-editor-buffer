namespace editor_buffer;
import std;
import os;
struct Snapshot { bytes: u8[8192] = [0; 8192], size: i64 = 0, anchor: i64 = 0, caret: i64 = 0, }
root struct Buffer { current: Snapshot = Snapshot { .. }, version: i64 = 0, history: Snapshot[8] = [Snapshot { .. }; 8], depth: i64 = 0, }
fn buffer_diagnostic(rc: i64) -> const u8[:] {
    let msgs = ["ok", "stale version", "invalid range", "too large", "invalid UTF-8", "empty history", "write failed"];
    if rc < 0 || rc >= msgs.len { return "unknown"; } return msgs[rc];
}
fn boundary(s: const Snapshot&, i: i64) -> bool {
    return i >= 0 && i <= s.size && (i == s.size || s.bytes[i] < 128 || s.bytes[i] >= 192);
}
fn select_range(b: Buffer&, anchor: i64, caret: i64) -> bool {
    if !boundary(b.current, anchor) || !boundary(b.current, caret) { return false; }
    b.current.anchor = anchor; b.current.caret = caret; return true;
}
fn position(s: const Snapshot&, line: i64&, column: i64&) {
    line = 0; column = 0; for i in s.caret {
        let c = s.bytes[i]; if c == 10 { line += 1; column = 0; } else if c < 128 || c >= 192 { column += 1; }
    }
}
fn apply_edit(b: Buffer&, version: i64, start: i64, end: i64, text: const u8[:]) -> i64 {
    if version != b.version || version == 9223372036854775807 { return 1; }
    if start > end || !boundary(b.current, start) || !boundary(b.current, end) { return 2; }
    let kept = b.current.size - (end - start); if text.len > 8192 - kept { return 3; }
    var canonical = str(""); each_utf8(text) { cp => push_utf8(canonical, cp); }
    if canonical[..] != text { return 4; }
    var next = Snapshot { size: kept + text.len, anchor: start + text.len, caret: start + text.len, .. };
    for i in start { next.bytes[i] = b.current.bytes[i]; }
    for i in text.len { next.bytes[start + i] = text[i]; }
    for i in b.current.size - end { next.bytes[next.caret + i] = b.current.bytes[end + i]; }
    if b.depth == 8 { for j in 7 { b.history[j] = b.history[j + 1]; } b.depth -= 1; }
    b.history[b.depth] = b.current; b.depth += 1; b.current = next; b.version += 1; return 0;
}
fn undo(b: Buffer&, version: i64) -> i64 {
    if version != b.version || version == 9223372036854775807 { return 1; }
    if b.depth == 0 { return 5; }
    b.depth -= 1; b.current = b.history[b.depth]; b.history[b.depth] = Snapshot { .. }; b.version += 1; return 0;
}
fn save(b: const Buffer&, path: const u8[:]) -> i64 {
    if !write_file_atomic(path, b.current.bytes[0..b.current.size]) { return 6; } return 0;
}
