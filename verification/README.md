# 有限域契约验证

- 实现提交 `0dd82a6055c46faeeb506fbc97f2660b5351c7c9`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为8 KiB UTF-8 文档，按字节半开区间替换且要求标量边界。保存八次撤销快照，恢复选区并递增版本。行列从零开始，按 LF 和标量计数。支持原子文件替换，未验证断电持久性、并发编辑、字簇列宽或重做。
- [独立判据及枚举](model.k) 生成 147 个观察值，期望为真的有 10 个，为假的有 137 个。
- 输入边界为初始文本 a中b，版本 0–2，起止字节各 0–6。显式列举合法边界，对照前后缀拼接结果、失败保留、成功撤销与新版本。文件落盘、逆向选区和历史淘汰见端到端。
- 契约文件 SHA-256 为 `cefb47d7d16dfe92f3a3603d158e9e331fbc08d4eadd102c6adf7b6c8a7096a0`。

## 结果

```text
states: 293 generated, 147 distinct, 0 left on queue, depth 2
actions (times enabled): Done=146 Evaluate=146
VERDICT: PASS
states: 295 generated, 148 distinct, 0 left on queue, depth 2
actions (times enabled): Done=147 Evaluate=147
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `!boundary(b.current, start)` 改为 `false` 后，第 67 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
