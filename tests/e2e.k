import std;
import codec_avro from "..";
fn main() {
    // fastavro 1.12.2 schemaless_writer for record R, projected with schemaless_reader.
    let s = "\xd8\x04\x04\x00z\x06茶\x01\xcf\x8c\x01";
    let w = [codec_avro::Field { name: "id", kind: "int", .. }, codec_avro::Field { name: "extra", kind: "bytes", .. }, codec_avro::Field { name: "title", kind: "string", .. }, codec_avro::Field { name: "ok", kind: "boolean", .. }, codec_avro::Field { name: "delta", kind: "long", .. }];
    let r = [w[2], codec_avro::Field { name: "id", kind: "long", .. }, w[4], codec_avro::Field { name: "added", kind: "long", has_default: true, fallback: "T" }];
    var out: codec_avro::Value[>..] = []; var p = 0;
    assert(codec_avro::resolve_record("", w[0..0], r[0..0], out, p) == 0);
    assert(codec_avro::resolve_record(s, w, r, out, p) == 0 && out.len == 4 && s[out[0].start..out[0].stop] == "茶" && out[1].number == 300 && out[2].number == -9000 && out[3].from_default && out[3].number == 42);
    for i in s.len { assert(codec_avro::resolve_record(s[0..i], w, r, out, p) == 1 && p <= i && out.len == 4); }
    assert(codec_avro::avro_diagnostic(codec_avro::resolve_record("\x02\xff", w[2..3], r[0..1], out, p)) == "invalid value");
    let w_long = [codec_avro::Field { name: "x", kind: "long", .. }];
    assert(codec_avro::resolve_record("\xff\xff\xff\xff\xff\xff\xff\xff\xff\x02", w_long, w_long, out, p) == 2);
    var e4:    codec_avro::Value[>..] = []; assert(codec_avro::resolve_record("\x08😀", w[2..3], r[0..1], e4, p) == 0);
    var again: codec_avro::Value[>..] = []; assert(codec_avro::resolve_record(s, w, r, again, p) == 0 && again[2].number == out[2].number);
    var enc: u8[>..] = [];
    assert(codec_avro::write_int(300, enc));
    let raw_extra: u8[2] = [0, 122];
    assert(codec_avro::write_bytes(raw_extra, enc));
    assert(codec_avro::write_string("茶", enc));
    assert(codec_avro::write_bool(true, enc));
    assert(codec_avro::write_long(-9000, enc));
    assert(enc[..] == s);
    assert(!codec_avro::write_string("\xff", enc));
    print("E2E OK");
}
