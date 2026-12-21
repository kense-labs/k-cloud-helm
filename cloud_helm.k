namespace cloud_helm;
import std;
import .internal.chart_version;
import .internal.val;
import .internal.yaml;
struct Chart { name: u8[..253] = "", version: u8[..255] = "", namespace_name: u8[..63] = "", source: u8[..2048] = "", target: u8[..63] = "" }
inline fn helm_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid YAML or document size"; } if rc == 2 { return "invalid chart metadata"; }
    if rc == 3 { return "invalid chart version"; } if rc == 4 { return "invalid HelmChart source or namespace"; } return "duplicate release or too many documents";
}
fn label(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 63 || s[0] == 45 || s[s.len - 1] == 45 { return false; }
    for c in s { if !(c >= 97 && c <= 122) && !(c >= 48 && c <= 57) && c != 45 { return false; } }
    return true;
}
fn chart_name(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 253 || ends_with(s, ".") { return false; }
    for part in split(s, 46) { if !label(part) { return false; } }
    return true;
}
fn decode(text: const u8[:], out: Chart&) -> i64 {
    var p = val::Pool { .. }; let obj, err = yaml::parse(p, text); if err.len > 0 || obj < 0 || p.vals[obj].kind != val::KIND_OBJ { return 1; }
    let api = val::obj_get_str(p, obj, "apiVersion");
    if api == "v1" || api == "v2" {
        let name = val::obj_get_str(p, obj, "name"); let version = val::obj_get_str(p, obj, "version");
        if !chart_name(name) || val::obj_has(p, obj, "kind") { return 2; }
        if version.len > 255 || ends_with(version, ".") || !chart_version::valid(version) { return 3; }
        out = Chart { name: name, version: version, .. }; return 0;
    }
    if api != "helm.cattle.io/v1" || val::obj_get_str(p, obj, "kind") != "HelmChart" { return 2; }
    let meta = val::obj_get(p, obj, "metadata"); let spec = val::obj_get(p, obj, "spec");
    let name = val::obj_get_str(p, meta, "name"); let ns = val::obj_get_str(p, meta, "namespace");
    if !chart_name(name) || !label(ns) { return 2; }
    let src = val::obj_get_str(p, spec, "chart"); let v = val::obj_get_str(p, spec, "version");
    let target = val::obj_get_str(p, spec, "targetNamespace");
    if src.len == 0 || src.len > 2048 || val::obj_has(p, spec, "chartContent") || v.len > 255 { return 4; }
    if val::obj_has(p, spec, "version") && v.len == 0 { return 4; }
    for c in src { if c <= 32 || c == 127 { return 4; } }
    if val::obj_has(p, spec, "targetNamespace") && !label(target) { return 4; }
    out = Chart { name, v, ns, src, if target.len == 0 { ns } else { target } }; return 0;
}
fn parse_chart(text: const u8[:], out: Chart[>..]&) -> i64 {
    if text.len == 0 || text.len > 1048576 || contains(text, 0) { return 1; }
    var pending: Chart[>..] = []; var start = 0; var pos = 0;
    while pos <= text.len {
        var end = pos; while end < text.len && text[end] != 10 { end += 1; }
        let line = text[pos..end];
        let marker = starts_with(line, "---") && (trim(line[3..]).len == 0 || starts_with(trim(line[3..]), "#"));
        if marker || end == text.len {
            let stop = if marker { pos } else { end }; let doc = text[start..stop];
            if trim(doc).len != 0 {
                if pending.len >= 64 { return 5; }
                var item = Chart { .. }; let rc = decode(doc, item); if rc != 0 { return rc; }
                for old in pending { if old.name[..] == item.name[..] && old.namespace_name[..] == item.namespace_name[..] { return 5; } }
                pending.push(item);
            }
            start = end + 1;
        }
        pos = end + 1;
    }
    if pending.len == 0 { return 1; } out.clear(); out.append(pending); return 0;
}
