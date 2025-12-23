import Foundation

struct Vec4 {
    var x, y, z, w: Float
}

struct Mat4 {
    var m0, m1, m2, m3,
        m4, m5, m6, m7,
        m8, m9, m10, m11,
        m12, m13, m14, m15: Float
}

@inline(__always)
func matMul(_ M: inout Mat4, _ v: Vec4) -> Vec4 {
    Vec4(
        x: M.m0*v.x + M.m4*v.y + M.m8*v.z + M.m12*v.w,
        y: M.m1*v.x + M.m5*v.y + M.m9*v.z + M.m13*v.w,
        z: M.m2*v.x + M.m6*v.y + M.m10*v.z + M.m14*v.w,
        w: 1.0
    )
}

@inline(__always)
func dot3(_ a: Vec4, _ b: Vec4) -> Float {
    a.x*b.x + a.y*b.y + a.z*b.z
}

let N = 10_000_000

let verts = UnsafeMutablePointer<Vec4>.allocate(capacity: N)
let norms = UnsafeMutablePointer<Vec4>.allocate(capacity: N)
let light = UnsafeMutablePointer<Float>.allocate(capacity: N)

for i in 0..<N {
    verts[i] = Vec4(x: Float(i & 1023) * 0.001, y: 0, z: 0, w: 1)
    norms[i] = Vec4(x: 0.577, y: 0.577, z: 0.577, w: 0)
}

var M = Mat4(
    m0:1, m1:0, m2:0, m3:0,
    m4:0, m5:1, m6:0, m7:0,
    m8:0, m9:0, m10:1, m11:0,
    m12:1, m13:2, m14:3, m15:1
)

let lightDir = Vec4(x: 0.3, y: 0.6, z: 0.7, w: 0)

for i in 0..<N {
    let p = matMul(&M, verts[i])
    var d = dot3(norms[i], lightDir)
    if d < 0 { d = 0 }
    light[i] = d * (p.x + p.y + p.z)
}

print(String(format: "%.6f", light[N-1]))
