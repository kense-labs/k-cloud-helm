namespace chart_version;

import std;

inline fn numeric(s: const u8[:]) -> bool { if s.len == 0 { return false; } for c in s { if !ascii::is_digit(c) { return false; } } return true; }
fn labels(s: const u8[:], pre: bool) -> bool {
    if s.len == 0 { return false; }
    for x in split(s, '.') { if x.len == 0 || (pre && x.len > 1 && x[0] == '0' && numeric(x)) { return false; }
        for c in x { if !ascii::is_alnum(c) && c != '-' { return false; } } } return true;
}
fn valid(s: const u8[:]) -> bool {
    let body, build, b = split_once(s, '+'); if b && !labels(build, false) { return false; }
    let core, pre, p = split_once(body, '-'); if p && !labels(pre, true) { return false; }
    let parts = split(core, '.'); if parts.len != 3 { return false; }
    for x in parts { if !numeric(x) || (x.len > 1 && x[0] == '0') { return false; } }
    return true;
}
