import std;
import cloud_helm from "..";
import cloud_helm.internal.val;
import cloud_helm.internal.yaml;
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
    exercise_yaml_branches();
    print("E2E OK");
}
fn y_ok(text: const u8[:]) {
    var p = val::Pool { .. };
    let id, err = yaml::parse(p, text);
    assert(id >= 0 && err.len == 0);
}

fn y_err(text: const u8[:]) {
    var p = val::Pool { .. };
    let id, err = yaml::parse(p, text);
    assert(id < 0 && err.len > 0);
}

fn exercise_yaml_branches() {
    var p = val::Pool { .. };
    let r0, e0 = yaml::parse(p, "\xef\xbb\xbf# head\r\n--- # start\r\na: 1\r\n...\r\n");
    assert(r0 >= 0 && e0.len == 0);
    assert(val::as_str(p, val::obj_get(p, r0, "a")).len == 0 && val::as_str(p, -1).len == 0);
    assert(val::clone(p, -1) == -1);
    val::obj_set_span(p, r0, val::intern(p, "a"), val::new_int(p, 2));

    y_ok("dq: \"\\\"\\\\\\/\\ \\n\\r\\t\\0\\a\\b\\v\\f\\e\\x41\\x4a\\x4F\\u0041\\u00e9\\u4e2d\\U0001F600\\q\"\n");
    y_ok("dq_fb: \"\\xZ\\u12\\uZZZZ\\U1234\\UZZZZZZZZ\"\n");
    y_ok("dq2: \"line1 \\\r\n  line2 \\\n  line3\r\n  folded\n\n  para  \"\n");
    y_ok("sq: 'it''s\r\n  folded\n\n  para' # c\n");
    y_ok("\"dqkey\": 1 # c\n'sqkey': 2\n");
    y_ok("s1: !!str 123\nn1: !!null x\nn2: ~\nn3: null\nn4: Null\nb1: true\nb2: False\n");
    y_ok("h1: +0x1f\nh2: -0x1A\nh3: 0xZZ\no1: +0o17\no2: -0o17\no3: 0o99\n");
    y_ok("i1: +42\ni2: -42\nf1: .inf\nf2: +.inf\nf3: -.inf\nf4: .nan\nf5: +1.5e-2\nf6: 1.2E+3\nf7: 1e\nf8: 1.2x\n");
    y_ok("ml: first line\n  second line\n\n  third line # end\nnext: http://host:80/x\n");
    y_ok("ml2: a\n  b\n---\n");
    y_ok("ml3: a\n  b\n...\n");
    y_ok("l1: | # c\r\n  a\r\n\r\n  b\r\n    ind\r\n\r\n");
    y_ok("l2: |-\n  a\n\n");
    y_ok("l3: |+\n  a\n\n");
    y_ok("l4: |2\n    a\n  b");
    y_ok("f1: >\n  a\n  b\n\n  c\n    d\n    e\n  f\n\n");
    y_ok("f2: >-\n  a\n  b\n\n");
    y_ok("f3: >+\n  a\n\n");
    y_ok("f4: >2\n    a\n  b");
    y_ok("e1: |\n\ne2: |+\n\n\ne3: |-\n\nnext: 1\n");
    y_ok("n: &an ~\nb: &ab true\ni: &ai 7\nf: &af 1.5\ns: &as hi\na: &aa [1, 2]\nm: &am\n  x: 1\n  y: 2\nm2: &am2 !tag\n  y: 9\n  z: 3\ncn: *an # c\ncb: *ab\nci: *ai\ncf: *af\ncs: *as\nca: *aa\ncm: *am\nmg1:\n  x: 10\n  <<: *am\nmg2:\n  <<: [*am, *am2]\n");
    y_ok("a: &dup 1\nb: &dup 2\nc: *dup\n");
    y_ok("a: []\nb: [1, 2, ]\nc: [1, [2, 3], {k: v, \"dq\": 'sq', 'sq2': 1, emp:, bare}]\nd: {} # c\n");
    y_ok("m: &fm {a: 1, b: 2}\nm2: &fm2 {b: 3, c: 4}\nf1: {a: 9, <<: *fm}\nf2: {<<: [*fm, *fm2]}\n");
    y_ok("[a\n  b,\n  c]\n");
    y_ok("[ # c\n  1, # c2\n  2, \"dqval\", &fa !ft foo   , *fa]\n");
    y_ok("[foo # c\n, bar \n  baz, p\n\n  q]\n");
    y_ok("s0: |\n\n  leading_blank\n");
    y_ok("a: \"foo \n  bar\"\n");
    y_ok("s1: |2\n  a\n    \n  b\ns2: >\n  a\n\n    b\n");
    y_ok("mlc: a\n  # comment\nk: 1\n");
    y_ok("a: 1\n- 2\n");
    y_ok("- 1\nk: 2\n");
    y_ok("- - a\n  - b\n- x: 1\n  y: 2\n-\n- \"dq\"\n- 'sq'\n- |\n  blk\n- [1, 2]\n");
    y_ok("k1: # c\n  - 1\n  - 2\nk2:\nk3: v\n");
    y_ok("a: {a: 1, a: 2}\n");
    y_ok("a: \"ok\"\na: 2\n");
    let bads = [
        "", "# only\n", "---\n...\n",
        "a: \"unterm", "a: \"\\",
        "a: 'unterm",
        "a: |x\n  hi\n", "a: |0\n  hi\n",
        "a: & 1\n", "a: *missing\n", "a: &r [*r]\n",
        "m: &m 1\na:\n  <<: *m\n", "a:\n  <<: [1]\n",
        "a: [1", "a: {", "a: {a: 1",
        "a: {<<: 1}", "a: {<<: [1]}",
        "\"badkey: 1\n", "'badkey: 1\n",
        "a: [1, *missing]\n",
        "a: {k: *missing}\n",
        "[& 1]\n",
        "[\"unterm",
        "[x: y]\n",
        "a: &r\n  b: *r\n",
    ];
    for b in bads { y_err(b); }
}
