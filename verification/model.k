import std;
import config_layers from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var c = config_layers::Config { .. };
    for i in 16 {
        config_layers::reset(c);
        var want = -1;
        for j in 4 {
            if (i & (1 << j)) != 0 {
                want = j;
                config_layers::merge(c, j, str("k=", j));
            }
        }
        let has_k = config_layers::has(c, "k");
        let got_i = config_layers::get_i64(c, "k", -1);
        let got_s = config_layers::get_or(c, "k", "none");
        let ok_base = config_layers::origin(c, "k") == want
            && has_k == (want >= 0)
            && got_i == want
            && (want < 0 && got_s == "none" || want >= 0 && config_layers::get(c, "k") == str(want))
            && !config_layers::merge(c, 9, "a=1;a=2")
            && config_layers::origin(c, "a") == -1;
        let rem_ok = if want >= 0 { config_layers::remove(c, "k") && config_layers::count(c) == 0 } else { !config_layers::remove(c, "k") && config_layers::count(c) == 0 };
        law(i, want >= 0, has_k, ok_base && rem_ok);
    }
}
