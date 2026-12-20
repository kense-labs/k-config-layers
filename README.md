# k-config-layers

K0201 · 多源配置合并 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按显式顺序叠加字符串键值并追溯来源。同层重复、非法键和容量不足均不提交该层。

## 架构与安装

公开接口与实现位于 [`config_layers.k`](config_layers.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_layers;`：

```sh
k add kense-labs/k-config-layers --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_layers.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：对 4 个可选层的全部组合检查最终值、来源及重复写入拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
