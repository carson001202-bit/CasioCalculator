import Foundation

/// Matrix and Vector operations (up to 4x4 matrices, 2D/3D vectors)
struct MatrixMath {

    static func add(_ a: [[Double]], _ b: [[Double]]) -> [[Double]]? {
        guard a.count == b.count, !a.isEmpty, a[0].count == b[0].count else { return nil }
        return zip(a, b).map { rowA, rowB in zip(rowA, rowB).map(+) }
    }

    static func subtract(_ a: [[Double]], _ b: [[Double]]) -> [[Double]]? {
        guard a.count == b.count, !a.isEmpty, a[0].count == b[0].count else { return nil }
        return zip(a, b).map { rowA, rowB in zip(rowA, rowB).map(-) }
    }

    static func multiply(_ a: [[Double]], _ b: [[Double]]) -> [[Double]]? {
        guard !a.isEmpty, !b.isEmpty, a[0].count == b.count else { return nil }
        let rows = a.count
        let cols = b[0].count
        let inner = b.count
        var result = Array(repeating: Array(repeating: 0.0, count: cols), count: rows)
        for i in 0..<rows {
            for j in 0..<cols {
                var sum = 0.0
                for k in 0..<inner {
                    sum += a[i][k] * b[k][j]
                }
                result[i][j] = sum
            }
        }
        return result
    }

    static func scalarMultiply(_ scalar: Double, _ a: [[Double]]) -> [[Double]] {
        a.map { row in row.map { $0 * scalar } }
    }

    static func transpose(_ a: [[Double]]) -> [[Double]] {
        guard !a.isEmpty else { return [] }
        let rows = a.count
        let cols = a[0].count
        var result = Array(repeating: Array(repeating: 0.0, count: rows), count: cols)
        for i in 0..<rows {
            for j in 0..<cols {
                result[j][i] = a[i][j]
            }
        }
        return result
    }

    static func determinant(_ a: [[Double]]) -> Double? {
        let n = a.count
        guard n > 0, a.allSatisfy({ $0.count == n }) else { return nil }
        if n == 1 { return a[0][0] }
        if n == 2 { return a[0][0] * a[1][1] - a[0][1] * a[1][0] }

        // Gaussian elimination with partial pivoting
        var mat = a
        var det = 1.0
        for i in 0..<n {
            var pivot = i
            for r in (i + 1)..<n where abs(mat[r][i]) > abs(mat[pivot][i]) {
                pivot = r
            }
            if abs(mat[pivot][i]) < 1e-14 { return 0 }
            if pivot != i {
                mat.swapAt(i, pivot)
                det = -det
            }
            det *= mat[i][i]
            for r in (i + 1)..<n {
                let factor = mat[r][i] / mat[i][i]
                for c in i..<n {
                    mat[r][c] -= factor * mat[i][c]
                }
            }
        }
        return det
    }

    static func inverse(_ a: [[Double]]) -> [[Double]]? {
        let n = a.count
        guard n > 0, a.allSatisfy({ $0.count == n }) else { return nil }
        var aug = Array(repeating: Array(repeating: 0.0, count: 2 * n), count: n)
        for i in 0..<n {
            for j in 0..<n { aug[i][j] = a[i][j] }
            aug[i][n + i] = 1.0
        }

        for i in 0..<n {
            var pivot = i
            for r in (i + 1)..<n where abs(aug[r][i]) > abs(aug[pivot][i]) {
                pivot = r
            }
            if abs(aug[pivot][i]) < 1e-14 { return nil }
            if pivot != i { aug.swapAt(i, pivot) }

            let diag = aug[i][i]
            for j in 0..<(2 * n) { aug[i][j] /= diag }

            for r in 0..<n where r != i {
                let factor = aug[r][i]
                for j in 0..<(2 * n) {
                    aug[r][j] -= factor * aug[i][j]
                }
            }
        }

        return aug.map { Array($0[n..<(2 * n)]) }
    }
}

struct VectorMath {

    static func add(_ a: [Double], _ b: [Double]) -> [Double]? {
        guard a.count == b.count else { return nil }
        return zip(a, b).map(+)
    }

    static func subtract(_ a: [Double], _ b: [Double]) -> [Double]? {
        guard a.count == b.count else { return nil }
        return zip(a, b).map(-)
    }

    static func dot(_ a: [Double], _ b: [Double]) -> Double? {
        guard a.count == b.count else { return nil }
        return zip(a, b).map(*).reduce(0, +)
    }

    static func cross(_ a: [Double], _ b: [Double]) -> [Double]? {
        guard a.count == 3 && b.count == 3 else { return nil }
        return [
            a[1] * b[2] - a[2] * b[1],
            a[2] * b[0] - a[0] * b[2],
            a[0] * b[1] - a[1] * b[0]
        ]
    }

    static func magnitude(_ a: [Double]) -> Double {
        Foundation.sqrt(a.map { $0 * $0 }.reduce(0, +))
    }

    static func angle(_ a: [Double], _ b: [Double], unit: AngleUnit) -> Double? {
        guard let d = dot(a, b) else { return nil }
        let mag = magnitude(a) * magnitude(b)
        guard mag > 0 else { return nil }
        let cosTheta = max(-1.0, min(1.0, d / mag))
        return MathFunctions.fromRadians(acos(cosTheta), unit: unit)
    }
}
