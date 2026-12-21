namespace config_layers;

import std;

struct Entry { key: u8[..127] = "", value: u8[..255] = "", layer: i64 = 0 }
struct Config { rows: Entry[128] = [Entry { .. }; 128], n: i64 = 0, last: i64 = -1 }
struct LayerSlot { layer: i64 = -1 }
struct LayerTrack { rows: LayerSlot[128] = [LayerSlot { .. }; 128] }
inline fn lookup(c: Config&, key: const u8[:]) -> i64 { for i in c.n { if c.rows[i & 127].key[..] == key { return i; } } return -1; }
inline fn merge(c: Config&, layer: i64, values: const u8[:]) -> bool {
    if layer <= c.last { return false; }
    var next = LayerTrack { .. };
    let orig_n = c.n;
    for i in orig_n { next.rows[i & 127].layer = c.rows[i & 127].layer; }
    let empty_s = values[0..0];
    var s_id: i64[128] = [0; 128]; var s_k: const u8[:][128] = [empty_s; 128]; var s_v: const u8[:][128] = [empty_s; 128];
    var sn = 0; var cur_n = orig_n;
    if values.len > 0 {
        var pos = 0; let vn = values.len;
        while pos <= vn {
            var end = pos; while end < vn && values[end] != ';' { end += 1; }
            let pair = values[pos..end];
            let key, v, ok = split_once(pair, '=');
            if !ok || key.len == 0 || key.len > 127 || v.len > 255 { return false; }
            var id = lookup(c, key);
            if id < 0 { for j in sn { if s_k[j & 127] == key { id = s_id[j & 127]; break; } } }
            if id >= 0 && next.rows[id].layer == layer { return false; }
            if id < 0 { if cur_n == 128 { return false; } id = cur_n; cur_n += 1; }
            next.rows[id & 127].layer = layer;
            let sj = sn & 127; s_id[sj] = id; s_k[sj] = key; s_v[sj] = v; sn += 1;
            if end == vn { break; }
            pos = end + 1;
        }
    }
    for j in sn { let jj = j & 127; let id = s_id[jj] & 127; c.rows[id] = Entry { s_k[jj], s_v[jj], layer }; }
    c.n = cur_n; c.last = layer; return true;
}
inline fn get(c: Config&, key: const u8[:]) -> const u8[:] { let i = lookup(c, key); if i < 0 { return ""; } return c.rows[i & 127].value[..]; }
inline fn origin(c: Config&, key: const u8[:]) -> i64 { let i = lookup(c, key); if i < 0 { return -1; } return c.rows[i & 127].layer; }
