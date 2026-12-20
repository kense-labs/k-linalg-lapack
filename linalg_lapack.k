namespace linalg_lapack;

import std;
import math;
import .internal.linalg_lapack_core;

struct LapackSolution {
    ok:       bool   = false,
    rc:       i64    = 0,
    n:        i64    = 0,
    x:        f64[8] = [0.0; 8],
    residual: f64    = 0.0,
}

fn lapack_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid dimension"; }
    if rc == 2 { return "shape mismatch"; }
    return "singular matrix";
}

fn solve_system(a: const f64[:], b: const f64[:], n: i64) -> LapackSolution {
    if n < 1 || n > 8 {
        return LapackSolution { ok: false, rc: 1, .. };
    }
    if a.len != n * n || b.len != n {
        return LapackSolution { ok: false, rc: 2, .. };
    }
    var m:   f64[64] = [0.0; 64];
    var rhs: f64[8]  = [0.0; 8];
    for i in 0..(n * n) { m[i] = a[i]; }
    for i in 0..n { rhs[i] = b[i]; }

    for k in 0..n {
        let p = linalg_lapack_core::pivot_row(m[..], n, k);
        if abs(m[p * n + k]) < 1.0e-12 {
            return LapackSolution { ok: false, rc: 3, .. };
        }
        if p != k {
            for j in k..n {
                let tmp = m[k * n + j];
                m[k * n + j] = m[p * n + j];
                m[p * n + j] = tmp;
            }
            let tb = rhs[k];
            rhs[k] = rhs[p];
            rhs[p] = tb;
        }
        for i in (k + 1)..n {
            let factor = m[i * n + k] / m[k * n + k];
            m[i * n + k] = 0.0;
            for j in (k + 1)..n {
                m[i * n + j] -= factor * m[k * n + j];
            }
            rhs[i] -= factor * rhs[k];
        }
    }

    var sol = LapackSolution { ok: true, rc: 0, n: n, .. };
    var i = n - 1;
    while i >= 0 {
        var s = rhs[i];
        for j in (i + 1)..n {
            s -= m[i * n + j] * sol.x[j];
        }
        sol.x[i] = s / m[i * n + i];
        i -= 1;
    }

    var max_res = 0.0;
    for r in 0..n {
        var ax = 0.0;
        for c in 0..n { ax += a[r * n + c] * sol.x[c]; }
        let err = abs(ax - b[r]);
        if err > max_res { max_res = err; }
    }
    sol.residual = max_res;
    return sol;
}
