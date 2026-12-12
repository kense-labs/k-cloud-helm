import std;
import cloud_helm from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let names = ["demo", "demo-crd", "-demo", "bad/name", ""];
    let versions = ["1.0.0", "1.0.0-beta.1", "1.0.0+ci", "01.0.0", "1.0", "1.2.3-01", "1.0.0+"];
    let api = ["v1", "v2", "v3"]; var n = 0;
    for a in 3 { for b in 5 { for c in 7 { for bad in 2 {
        var doc = str("apiVersion: ", api[a], "\nname: \"", names[b], "\"\nversion: \"", versions[c], "\"\n");
        if bad == 1 { doc.append("---\napiVersion: v2\nname: later\nversion: invalid\n"); }
        var old: cloud_helm::Chart[>..] = []; old.push(cloud_helm::Chart { name: "original", .. });
        let rc = cloud_helm::parse_chart(doc, old); let ok = a < 2 && b < 2 && c < 3 && bad == 0;
        law(n, ok, rc == 0, old.len == 1 && (if ok { old[0].name[..] == names[b] && old[0].version[..] == versions[c] } else { old[0].name[..] == "original" })); n += 1;
    } } } }
    let namespaces = ["kube-system", "default", "bad/name", "-bad"];
    let charts = ["traefik", "https://%{KUBERNETES_API}%/static/charts/app.tgz", "bad name", ""];
    for a in 4 { for b in 4 { for c in 4 {
        let doc = str("apiVersion: helm.cattle.io/v1\nkind: HelmChart\nmetadata:\n  name: app\n  namespace: ", namespaces[a], "\nspec:\n  chart: \"", charts[b], "\"\n");
        var input = str(doc); if c == 1 { input.append("---\n"); input.append(doc); } if c == 2 { input.append("  targetNamespace: bad/name\n"); } if c == 3 { input.append("  targetNamespace: jobs\n"); }
        var records: cloud_helm::Chart[>..] = []; let rc = cloud_helm::parse_chart(input, records); let ok = a < 2 && b < 2 && (c == 0 || c == 3);
        law(n, ok, rc == 0, if ok { records.len == 1 && records[0].source[..] == charts[b] && records[0].target[..] == (if c == 3 { "jobs" } else { namespaces[a] }) } else { records.len == 0 }); n += 1;
    } } }
}
