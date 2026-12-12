import std;
import cloud_helm from "..";
import os;
fn main() {
    let bundle = """
    ---
    apiVersion: helm.cattle.io/v1
    kind: HelmChart
    metadata:
      name: demo-crd
      namespace: kube-system
    spec:
      chart: https://%{KUBERNETES_API}%/static/charts/demo-crd.tgz
    ---
    apiVersion: helm.cattle.io/v1
    kind: HelmChart
    metadata:
      name: demo
      namespace: kube-system
    spec:
      chart: demo
      version: "3.x"
      targetNamespace: demo
      valuesContent: |-
        name: demo
        ---
    """;
    var charts: cloud_helm::Chart[>..] = [];
    assert(cloud_helm::parse_chart(bundle, charts) == 0 && charts.len == 2 && charts[1].target[..] == "demo" && charts[0].target[..] == "kube-system");
    let dup = str(bundle, "\n---\n", bundle); assert(cloud_helm::parse_chart(dup, charts) == 5 && charts.len == 2);
    assert(cloud_helm::parse_chart("apiVersion: v2\nname: test\nversion: 2.1.0-rc.1+build", charts) == 0 && charts.len == 1);
    let av = args(); if av.len == 3 && av[1] == "--manifest" {
        var source = str(""); assert(read_file(av[2], source)); assert(cloud_helm::parse_chart(source, charts) == 0);
        for chart in charts { print(chart.namespace_name, "/", chart.name); }
    }
    print("E2E OK");
}
