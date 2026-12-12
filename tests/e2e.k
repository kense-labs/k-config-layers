import std;
import config_layers from "..";

fn main() {
    var c = config_layers::Config { .. }; assert(config_layers::merge(c, 0, "port=80") && config_layers::merge(c, 1, "port=3000") && config_layers::merge(c, 2, "port=8080")); assert(config_layers::get(c, "port") == "8080" && config_layers::origin(c, "port") == 2); assert(!config_layers::merge(c, 3, "x=1;x=2") && config_layers::origin(c, "x") == -1);
    print("E2E OK");
}
