import std;
import config_layers from "..";

fn main() {
    var c = config_layers::Config { .. };
    assert(config_layers::count(c) == 0);
    assert(!config_layers::has(c, "port"));
    assert(config_layers::get_or(c, "port", "80") == "80");
    assert(config_layers::get_i64(c, "port", 80) == 80);

    assert(config_layers::merge(c, 0, "port=80;host=localhost") && config_layers::merge(c, 1, "port=3000") && config_layers::merge(c, 2, "port=8080"));
    assert(config_layers::count(c) == 2);
    assert(config_layers::has(c, "port") && config_layers::has(c, "host"));
    assert(config_layers::get(c, "port") == "8080" && config_layers::origin(c, "port") == 2);
    assert(config_layers::get_or(c, "port", "80") == "8080");
    assert(config_layers::get_i64(c, "port", 0) == 8080);
    assert(config_layers::get_i64(c, "host", -1) == -1);
    assert(!config_layers::merge(c, 3, "x=1;x=2") && config_layers::origin(c, "x") == -1);

    assert(config_layers::remove(c, "host") && !config_layers::has(c, "host") && config_layers::count(c) == 1);
    assert(!config_layers::remove(c, "missing"));

    config_layers::reset(c);
    assert(config_layers::count(c) == 0 && !config_layers::has(c, "port"));
    assert(config_layers::merge(c, 0, "n=-42") && config_layers::get_i64(c, "n", 0) == -42);

    print("E2E OK");
}
