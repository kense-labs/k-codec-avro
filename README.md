# k-codec-avro

K0264 · 模式演进编码 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://avro.apache.org/docs/1.12.0/specification/ 的基本类型读取单条二进制记录，按读取模式重排字段、跳过未知项、填入二进制默认值，支持 int 提升为 long 及 string 与 bytes 的有效编码转换。返回整数或字节范围，默认值范围相对 fallback。浮点保留原字节，不支持复合类型、别名或容器文件。

## 架构与安装

根门面 [`codec_avro.k`](codec_avro.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_avro;`：

```sh
k add kense-labs/k-codec-avro --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_avro.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：-8 至 7 的写入整数、两种字段名、三种读取类型和默认值开关，核对投影值、默认来源及失败保留。另测 fastavro 1.12.2 固定向量的读写模式、未知字段、逐前缀截断、空记录、非法编码及重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
