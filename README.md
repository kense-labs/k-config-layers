# k-config-layers

K 语言的多源配置合并库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按显式顺序叠加字符串键值并追溯来源。同层重复、非法键和容量不足均不提交该层。

## 使用

```k
import config_layers from "kense-labs/k-config-layers@main";
```

[实际接口](config_layers.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为对 4 个可选层的全部组合检查最终值、来源及重复写入拒绝。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
