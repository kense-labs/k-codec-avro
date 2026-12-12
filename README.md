# k-codec-avro

K0264 · 模式演进编码 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://avro.apache.org/docs/1.12.0/specification/ 的基本类型读取单条二进制记录，按读取模式重排字段、跳过未知项、填入二进制默认值，支持 int 提升为 long 及 string 与 bytes 的有效编码转换。返回整数或字节范围，默认值范围相对 fallback。浮点保留原字节，不支持复合类型、别名或容器文件。

## 使用与验证

在消费项目运行 `k add kense-labs/k-codec-avro` 和 `k lock`，然后在源码中使用 `import codec_avro;`。

[实现](codec_avro.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

-8 至 7 的写入整数、两种字段名、三种读取类型和默认值开关，核对投影值、默认来源及失败保留。另测 fastavro 1.12.2 固定向量的读写模式、未知字段、逐前缀截断、空记录、非法编码及重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
