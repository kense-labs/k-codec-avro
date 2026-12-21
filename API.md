# 模式演进编码接口草案

建议导入名为 `codec_avro`。以下为讨论用伪签名，未承诺 K ABI。

```text
resolve_record(src: const u8[:], writer: const Field[:], reader: const Field[:], out: Value[>..]&, offset: i64&) -> i64
long_value(s: const u8[:], p: i64&, v: i64&) -> i64
write_long(v: i64, out: u8[>..]&) -> bool
write_int(v: i64, out: u8[>..]&) -> bool
write_bool(v: bool, out: u8[>..]&) -> bool
write_bytes(s: const u8[:], out: u8[>..]&) -> bool
write_string(s: const u8[:], out: u8[>..]&) -> bool
avro_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为模式演进编码构造最小有效模式与二进制片段，调用 resolve_record。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
