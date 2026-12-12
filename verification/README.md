# 有限域契约验证

- 实现提交 `3f87eaf3a52ec9e484a97ca6e1d47a07546c68b3`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为解析 Chart.yaml v1/v2 元数据和 helm.cattle.io/v1 HelmChart 清单的名称、命名空间、目标、来源和版本，支持最多 64 份由顶格分隔符分开的文档，总计 1 MiB。Chart.yaml 使用严格 SemVer，资源中的版本选择器按字符串保留。只读取元数据，不识别内联包、不渲染、下载或安装，也不验证完整 YAML 模式。
- [独立判据及枚举](model.k) 生成 274 个观察值，期望为真的有 20 个，为假的有 254 个。
- 输入边界为三种 API、五个名称、七种版本以及错误尾文档。另组合四个命名空间、四种图表来源和四种重复或覆盖状态。检查失败无部分发布。可将 --manifest 和文件名传给原生测试程序读取额外清单。
- 契约文件 SHA-256 为 `1424b1c179cb27f93182b71b58d6bac3e99e531b9f3c49d2d3e710ae9424976b`。

## 结果

```text
states: 547 generated, 274 distinct, 0 left on queue, depth 2
actions (times enabled): Done=273 Evaluate=273
VERDICT: PASS
states: 549 generated, 275 distinct, 0 left on queue, depth 2
actions (times enabled): Done=274 Evaluate=274
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `api == "v1" || api == "v2"` 改为 `api == "v1" || api == "v3"` 后，第 70 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
