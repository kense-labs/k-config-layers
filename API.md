# 多源配置合并接口草案

建议导入名为 `config_layers`。以下为讨论用伪签名，未承诺 K ABI。

```text
reset(c)
count(c) -> i64
lookup(c, key) -> i64
has(c, key) -> bool
merge(c, layer, values) -> bool
get(c, key) -> const u8[:]
get_or(c, key, fallback) -> const u8[:]
get_i64(c, key, fallback) -> i64
origin(c, key) -> i64
remove(c, key) -> bool
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「默认端口 80、文件端口 3000、命令行端口 8080」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
