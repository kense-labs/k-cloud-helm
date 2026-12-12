# k-cloud-helm

K0985 · 部署包清单 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 Chart.yaml v1/v2 元数据和 helm.cattle.io/v1 HelmChart 清单的名称、命名空间、目标、来源和版本，支持最多 64 份由顶格分隔符分开的文档，总计 1 MiB。Chart.yaml 使用严格 SemVer，资源中的版本选择器按字符串保留。只读取元数据，不识别内联包、不渲染、下载或安装，也不验证完整 YAML 模式。

## 使用与验证

在消费项目运行 `k add kense-labs/k-cloud-helm` 和 `k lock`，然后在源码中使用 `import cloud_helm;`。

[实现](cloud_helm.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三种 API、五个名称、七种版本以及错误尾文档。另组合四个命名空间、四种图表来源和四种重复或覆盖状态。检查失败无部分发布。可将 --manifest 和文件名传给原生测试程序读取额外清单。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
