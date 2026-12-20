# k-cloud-helm

K0985 · 部署包清单 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 Chart.yaml v1/v2 元数据和 helm.cattle.io/v1 HelmChart 清单的名称、命名空间、目标、来源和版本，支持最多 64 份由顶格分隔符分开的文档，总计 1 MiB。Chart.yaml 使用严格 SemVer，资源中的版本选择器按字符串保留。只读取元数据，不识别内联包、不渲染、下载或安装，也不验证完整 YAML 模式。

## 架构与安装

根门面 [`cloud_helm.k`](cloud_helm.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import cloud_helm;`：

```sh
k add kense-labs/k-cloud-helm --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](cloud_helm.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三种 API、五个名称、七种版本以及错误尾文档。另组合四个命名空间、四种图表来源和四种重复或覆盖状态。检查失败无部分发布。可将 --manifest 和文件名传给原生测试程序读取额外清单。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
