# 有限域契约验证

- 实现提交 `2b5f83a6ae19eaed0892978e89add41f04c2386b`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://avro.apache.org/docs/1.12.0/specification/ 的基本类型读取单条二进制记录，按读取模式重排字段、跳过未知项、填入二进制默认值，支持 int 提升为 long 及 string 与 bytes 的有效编码转换。返回整数或字节范围，默认值范围相对 fallback。浮点保留原字节，不支持复合类型、别名或容器文件。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 112 个，为假的有 80 个。
- 输入边界为-8 至 7 的写入整数、两种字段名、三种读取类型和默认值开关，核对投影值、默认来源及失败保留。另测 fastavro 1.12.2 固定向量的读写模式、未知字段、逐前缀截断、空记录、非法编码及重放。
- 契约文件 SHA-256 为 `16e8020837c1d45a9deb53897afc7e74e110c1a8f7ba92d3d031af7c3b0e000d`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `(b0 >> 1) ^ -(b0 & 1)` 改为 `(b0 >> 1) ^ -(b0 & 1) - (b0 & 1)` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
