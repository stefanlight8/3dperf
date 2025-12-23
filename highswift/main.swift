import Foundation

struct Vec4 {
    var x, y, z, w: Float
}

struct Mat4 {
    var m: [Float]
}

@inline(__always)
func matMul(_ M: Mat4, _ v: Vec4) -> Vec4 {
    Vec4(
        x: M.m[0]*v.x + M.m[4]*v.y + M.m[8]*v.z + M.m[12]*v.w,
        y: M.m[1]*v.x + M.m[5]*v.y + M.m[9]*v.z + M.m[13]*v.w,
        z: M.m[2]*v.x + M.m[6]*v.y + M.m[10]*v.z + M.m[14]*v.w,
        w: 1.0
    )
}

@inline(__always)
func dot3(_ a: Vec4, _ b: Vec4) -> Float {
    a.x*b.x + a.y*b.y + a.z*b.z
}

let N = 10_000_000

var verts = [Vec4](repeating: Vec4(x: 0, y: 0, z: 0, w: 1), count: N)

for i in 0..<N {
    let idxF = Float(i & 1023) * 0.001
    verts[i] = Vec4(x: idxF, y: 0, z: 0, w: 1)
}

var norms = Array(repeating: Vec4(x: 0.577, y: 0.577, z: 0.577, w: 0), count: N)
var light = Array(repeating: Float(0), count: N)

let M = Mat4(m: [
    1,0,0,0,
    0,1,0,0,
    0,0,1,0,
    1,2,3,1
])

let lightDir = Vec4(x: 0.3, y: 0.6, z: 0.7, w: 0)

for i in 0..<N {
    let p = matMul(M, verts[i])
    var d = dot3(norms[i], lightDir)
    if d < 0 { d = 0 }
    light[i] = d * (p.x + p.y + p.z)
}

print(String(format: "%.6f", light[N-1]))