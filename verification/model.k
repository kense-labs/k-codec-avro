import std;
import codec_avro from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0; let w = [codec_avro::Field { name: "a", kind: "int", .. }];
    var out: codec_avro::Value[>..] = [];
    for v in -8..8 { for key in ["a", "b"] { for kind in ["int", "long", "boolean"] { for fallback in [true, false] {
        let r = [codec_avro::Field { name: key, kind: kind, has_default: fallback, fallback: "\x00" }];
        var src: u8[>..] = []; out.clear();
        codec_avro::write_int(v, src);
        var p = 0;
        let rc = codec_avro::resolve_record(src, w, r, out, p);
        let valid = if key == "a" { kind != "boolean" } else { fallback };
        let ok = if valid { out.len == 1 && out[0].number == (if key == "a" { v } else { 0 }) && out[0].from_default == (key == "b") && p == 1 } else { out.len == 0 && rc == (if key == "a" { 5 } else { 4 }) };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
}
