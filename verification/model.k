import std;
import config_layers from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 16 { var c = config_layers::Config { .. }; var want = -1; for j in 4 { if (i & (1 << j)) != 0 { want = j; config_layers::merge(c, j, str("k=", j)); } }
        law(i, want >= 0, config_layers::origin(c, "k") >= 0, config_layers::origin(c, "k") == want && (want < 0 || config_layers::get(c, "k") == str(want)) && !config_layers::merge(c, 9, "a=1;a=2") && config_layers::origin(c, "a") == -1); }
}
