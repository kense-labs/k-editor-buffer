import std;
import editor_buffer from "..";
import os;
fn main() {
    var b = editor_buffer::Buffer { .. }; var other = editor_buffer::Buffer { .. };
    assert(editor_buffer::apply_edit(b, 0, 0, 0, "K语言\nend") == 0);
    assert(editor_buffer::select_range(b, 7, 1));
    assert(editor_buffer::apply_edit(b, 1, 1, 7, "🙂\n文") == 0);
    var line = 0; var col = 0; editor_buffer::position(b.current, line, col);
    assert(line == 1 && col == 1 && b.current.caret == 9 && b.current.anchor == 9);
    assert(editor_buffer::buffer_diagnostic(editor_buffer::apply_edit(b, 1, 0, 1, "!")) == "stale version");
    assert(editor_buffer::apply_edit(b, 2, 2, 3, "X") == 2 && editor_buffer::apply_edit(b, 2, 0, 0, "\xff") == 4);
    var dir = str(""); assert(temp_dir(dir)); let path = str(dir, "/kbuffer-", clock_ns()); defer delete_file(path);
    assert(editor_buffer::save(b, path) == 0);
    var edited = str(""); assert(read_file(path, edited) && edited[..] == "K🙂\n文\nend");
    assert(editor_buffer::undo(b, 2) == 0 && b.version == 3 && b.current.anchor == 7 && b.current.caret == 1);
    assert(editor_buffer::save(b, path) == 0);
    var restored = str(""); assert(read_file(path, restored) && restored[..] == "K语言\nend");
    for i in 10 { assert(editor_buffer::apply_edit(other, i, 0, 0, "a") == 0); }
    for i in 8 { assert(editor_buffer::undo(other, 10 + i) == 0); }
    assert(editor_buffer::undo(other, 18) == 5 && other.current.size == 2 && b.version == 3);
    print("E2E OK");
}
