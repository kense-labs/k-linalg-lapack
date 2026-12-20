import std;
import math;
import linalg_lapack from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ns = [0, 1, 2, 8];
    for ni in 0..4 {
        let n = ns[ni];
        for diag_i in 0..3 {
            for rhs_i in 1..4 {
                let nn = if n < 1 { 1 } else { n };
                var a: f64[>..] = [];
                var b: f64[>..] = [];
                for r in 0..nn {
                    for c in 0..nn {
                        if r == c {
                            a.push(if diag_i == 0 { 0.0 } else { (diag_i + 1) * 1.0 });
                        } else {
                            a.push(0.0);
                        }
                    }
                    b.push((rhs_i + r) * 1.0);
                }
                let res = linalg_lapack::solve_system(a[..], b[..], n);
                let exp = n >= 1 && n <= 8 && diag_i > 0;
                var post = !exp && res.rc > 0;
                if exp {
                    let expected_x0 = (rhs_i * 1.0) / ((diag_i + 1) * 1.0);
                    post = res.rc == 0 && res.residual < 1.0e-10 && abs(res.x[0] - expected_x0) < 1.0e-10;
                }
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
