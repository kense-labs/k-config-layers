namespace config_layers;

import std;

struct Entry { key: u8[..127] = "", value: u8[..255] = "", layer: i64 = 0 }
struct Config { rows: Entry[128] = [Entry { .. }; 128], n: i64 = 0, last: i64 = -1 }
fn lookup(c: Config&, key: const u8[:]) -> i64 { for i in c.n { if c.rows[i].key[..] == key { return i; } } return -1; }
fn merge(c: Config&, layer: i64, values: const u8[:]) -> bool {
    if layer <= c.last { return false; }
    var next = c;
    if values.len > 0 { for pair in split(values, ';') {
        let key, v, ok = split_once(pair, '=');
        if !ok || key.len == 0 || key.len > 127 || v.len > 255 { return false; }
        var id = lookup(next, key);
        if id >= 0 && next.rows[id].layer == layer { return false; }
        if id < 0 { if next.n == 128 { return false; } id = next.n; next.n += 1; }
        next.rows[id] = Entry { key, v, layer };
    } }
    next.last = layer; c = next; return true;
}
fn get(c: Config&, key: const u8[:]) -> const u8[:] { let i = lookup(c, key); if i < 0 { return ""; } return c.rows[i].value[..]; }
fn origin(c: Config&, key: const u8[:]) -> i64 { let i = lookup(c, key); if i < 0 { return -1; } return c.rows[i].layer; }
