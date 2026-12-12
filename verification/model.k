import std;
import editor_buffer from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for v in 3 { for start in 7 { for end in 7 {
        var b = editor_buffer::Buffer { .. };
        let src = "a中b"; assert(editor_buffer::apply_edit(b, 0, 0, 0, src) == 0);
        let want = v == 1 && start <= end && (start <= 1 || start == 4 || start == 5) && (end <= 1 || end == 4 || end == 5);
        let rc = editor_buffer::apply_edit(b, v, start, end, "!");
        var expected = str("");
        if want { expected.append(src[0..start]); expected.append("!"); expected.append(src[end..]); } else { expected.append(src); }
        var ok = b.current.bytes[0..b.current.size] == expected[..] && b.version == (if want { 2 } else { 1 }) && b.depth == b.version;
        if want { ok = ok && editor_buffer::undo(b, 2) == 0 && b.current.bytes[0..b.current.size] == src && b.version == 3; }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
