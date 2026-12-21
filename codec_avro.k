namespace codec_avro;

import std;
import .internal.text_utf8;

struct Field { name: const u8[:], kind: const u8[:], has_default: bool = false, fallback: const u8[:] = "" }
struct Value { number: i64 = 0, start: i64, stop: i64, from_default: bool = false }

inline fn avro_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "short read"; }
    if rc == 2 { return "invalid value"; }
    if rc == 3 { return "invalid schema"; }
    if rc == 4 { return "missing field"; }
    if rc == 5 { return "incompatible type"; }
    if rc == 6 { return "invalid default"; }
    return "trailing bytes";
}

inline fn long_value(s: const u8[:], p: i64&, v: i64&) -> i64 {
    let n = s.len;
    if p < 0 || p >= n { return 1; }
    let c0 = s[p];
    if c0 < 128 {
        p += 1;
        let b0 = c0 as i64;
        v = (b0 >> 1) ^ -(b0 & 1);
        return 0;
    }
    var bits: u64 = c0 & 127;
    p += 1;
    for i in 1..10 {
        if p >= n { return 1; }
        let c = s[p];
        if i == 9 && c > 1 { return 2; }
        p += 1;
        bits |= ((c & 127) as u64) << (7 * i);
        if c < 128 {
            v = ((bits >> 1) as i64) ^ -((bits & 1) as i64);
            return 0;
        }
    }
    return 2;
}

inline fn write_long(v: i64, out: u8[>..]&) -> bool {
    var u: u64 = ((v << 1) ^ (v >> 63)) as u64;
    while u >= 128 {
        out.push(((u & 127) | 128) as! u8);
        u >>= 7;
    }
    out.push(u as! u8);
    return true;
}

inline fn write_int(v: i64, out: u8[>..]&) -> bool {
    if v < -2147483648 || v > 2147483647 { return false; }
    return write_long(v, out);
}

inline fn write_bool(v: bool, out: u8[>..]&) -> bool {
    out.push((if v { 1 } else { 0 }) as! u8);
    return true;
}

inline fn write_bytes(s: const u8[:], out: u8[>..]&) -> bool {
    write_long(s.len, out);
    out.append(s);
    return true;
}

inline fn write_string(s: const u8[:], out: u8[>..]&) -> bool {
    if !text_utf8::valid(s) { return false; }
    return write_bytes(s, out);
}

fn read(s: const u8[:], p: i64&, kind: const u8[:], v: Value&) -> i64 {
    let slen = s.len;
    v.start = p;
    if kind == "boolean" {
        if p < 0 || p >= slen { return 1; }
        if s[p] > 1 { return 2; }
        v.number = s[p];
        p += 1;
    } else if kind == "float" || kind == "double" {
        let width = if kind == "float" { 4 } else { 8 };
        if width > slen - p { return 1; }
        p += width;
    } else if kind != "null" {
        var n = 0;
        let rc = long_value(s, p, n);
        if rc != 0 { return rc; }
        if kind == "string" || kind == "bytes" {
            if n < 0 { return 2; }
            if p < 0 || n > slen - p { return 1; }
            let st = p;
            v.start = st;
            p += n;
            if kind == "string" && !text_utf8::valid(s[st..st + n]) { return 2; }
        } else {
            if kind == "int" && (n < -2147483648 || n > 2147483647) { return 2; }
            v.number = n;
        }
    }
    v.stop = p;
    return 0;
}

fn check(schema: const Field[:]) -> bool {
    for f, i in schema {
        if f.name.len == 0 { return false; }
        for j in i {
            if schema[j].name == f.name { return false; }
        }
        let t = f.kind;
        if t != "int" && t != "long" && t != "string" && t != "bytes" && t != "boolean" && t != "null" && t != "float" && t != "double" {
            return false;
        }
    }
    return true;
}

fn resolve_record(src: const u8[:], writer: const Field[:], reader: const Field[:], out: Value[>..]&, offset: i64&) -> i64 {
    offset = 0;
    if !check(writer) || !check(reader) { return 3; }
    let base = out.len;
    var vals_stack: Value[16] = [Value { start: 0, stop: 0, .. }; 16];
    var vals_dyn: Value[>..] = [];
    let wlen = writer.len;
    for f, i in writer {
        var v = Value { start: 0, stop: 0, .. };
        let rc = read(src, offset, f.kind, v);
        if rc != 0 { return rc; }
        if i < 16 { vals_stack[i] = v; } else { vals_dyn.push(v); }
    }
    if offset != src.len { return 7; }
    for f in reader {
        var found = false;
        for w, j in writer {
            if w.name != f.name { continue; }
            if j < wlen {
                let v = if j < 16 { vals_stack[j] } else { vals_dyn[j - 16] };
                if f.kind != w.kind
                    && !(w.kind == "int" && f.kind == "long")
                    && !(w.kind == "string" && f.kind == "bytes")
                    && !(w.kind == "bytes" && f.kind == "string" && v.start >= 0 && v.stop >= v.start && v.stop <= src.len && text_utf8::valid(src[v.start..v.stop])) {
                    offset = v.start;
                    while out.len > base { out.pop(); }
                    return 5;
                }
                out.push(v);
                found = true;
                break;
            }
        }
        if !found {
            if !f.has_default {
                while out.len > base { out.pop(); }
                return 4;
            }
            var v = Value { start: 0, stop: 0, from_default: true, .. };
            var p = 0;
            if read(f.fallback, p, f.kind, v) != 0 || p != f.fallback.len {
                while out.len > base { out.pop(); }
                return 6;
            }
            out.push(v);
        }
    }
    return 0;
}
