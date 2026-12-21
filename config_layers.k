namespace config_layers;

import std;

struct Entry { key: u8[..127] = "", value: u8[..255] = "", layer: i64 = 0 }
struct Config { rows: Entry[128] = [Entry { .. }; 128], n: i64 = 0, last: i64 = -1 }

inline fn reset(c: Config&) {
    c.n = 0;
    c.last = -1;
}

inline fn count(c: Config&) -> i64 { return c.n; }

inline fn lookup(c: Config&, key: const u8[:]) -> i64 {
    for i in c.n {
        if c.rows[i & 127].key[..] == key { return i; }
    }
    return -1;
}

inline fn has(c: Config&, key: const u8[:]) -> bool { return lookup(c, key) >= 0; }

inline fn merge(c: Config&, layer: i64, values: const u8[:]) -> bool {
    if layer <= c.last { return false; }
    let orig_n = c.n;
    let empty_s = values[0..0];
    var s_id: i64[128] = [0; 128];
    var s_k: const u8[:][128] = [empty_s; 128];
    var s_v: const u8[:][128] = [empty_s; 128];
    var sn = 0;
    var cur_n = orig_n;
    if values.len > 0 {
        var pos = 0;
        let vn = values.len;
        while pos <= vn {
            var eq = -1;
            var end = pos;
            while end < vn && values[end] != ';' {
                if eq < 0 && values[end] == '=' { eq = end; }
                end += 1;
            }
            if eq <= pos { return false; }
            let key = values[pos..eq];
            let v = values[(eq + 1)..end];
            if key.len > 127 || v.len > 255 { return false; }
            for j in sn {
                if s_k[j & 127] == key { return false; }
            }
            var id = lookup(c, key);
            if id < 0 {
                if cur_n == 128 { return false; }
                id = cur_n;
                cur_n += 1;
            }
            let sj = sn & 127;
            s_id[sj] = id;
            s_k[sj] = key;
            s_v[sj] = v;
            sn += 1;
            if end == vn { break; }
            pos = end + 1;
        }
    }
    for j in sn {
        let jj = j & 127;
        let id = s_id[jj] & 127;
        c.rows[id] = Entry { s_k[jj], s_v[jj], layer };
    }
    c.n = cur_n;
    c.last = layer;
    return true;
}

inline fn get(c: Config&, key: const u8[:]) -> const u8[:] {
    let i = lookup(c, key);
    if i < 0 { return ""; }
    return c.rows[i & 127].value[..];
}

inline fn get_or(c: Config&, key: const u8[:], fallback: const u8[:]) -> const u8[:] {
    let i = lookup(c, key);
    if i < 0 { return fallback; }
    return c.rows[i & 127].value[..];
}

inline fn get_i64(c: Config&, key: const u8[:], fallback: i64) -> i64 {
    let i = lookup(c, key);
    if i < 0 { return fallback; }
    let v = c.rows[i & 127].value[..];
    if v.len == 0 { return fallback; }
    var neg = false;
    var p = 0;
    if v[0] == '-' {
        neg = true;
        p = 1;
        if p == v.len { return fallback; }
    }
    var acc: i64 = 0;
    while p < v.len {
        let ch = v[p];
        if ch < '0' || ch > '9' { return fallback; }
        acc = acc * 10 + (ch - '0');
        p += 1;
    }
    return if neg { -acc } else { acc };
}

inline fn origin(c: Config&, key: const u8[:]) -> i64 {
    let i = lookup(c, key);
    if i < 0 { return -1; }
    return c.rows[i & 127].layer;
}

inline fn remove(c: Config&, key: const u8[:]) -> bool {
    let i = lookup(c, key);
    if i < 0 { return false; }
    let last_idx = c.n - 1;
    if i != last_idx {
        c.rows[i & 127] = c.rows[last_idx & 127];
    }
    c.n = last_idx;
    return true;
}
