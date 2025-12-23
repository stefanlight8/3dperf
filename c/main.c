#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

typedef struct { float x, y, z, w; } Vec4;
typedef struct { float m[16]; } Mat4;

static inline Vec4 mat_mul(const Mat4* M, Vec4 v) {
    return (Vec4){
        M->m[0]*v.x + M->m[4]*v.y + M->m[8]*v.z + M->m[12]*v.w,
        M->m[1]*v.x + M->m[5]*v.y + M->m[9]*v.z + M->m[13]*v.w,
        M->m[2]*v.x + M->m[6]*v.y + M->m[10]*v.z + M->m[14]*v.w,
        1.0f
    };
}

int main() {
    const size_t N = 10*1000*1000;
    Vec4* verts = malloc(sizeof(Vec4)*N);
    Vec4* norms = malloc(sizeof(Vec4)*N);
    float* light = malloc(sizeof(float)*N);

    for (size_t i=0;i<N;i++){
        verts[i] = (Vec4){ .x=(float)(i&1023)*0.001f, .y=0, .z=0, .w=1 };
        norms[i] = (Vec4){ .x=0.577f, .y=0.577f, .z=0.577f, .w=0 };
    }

    Mat4 M = {.m = {
        1,0,0,0,
        0,1,0,0,
        0,0,1,0,
        1,2,3,1
    }};
    Vec4 light_dir = {0.3f,0.6f,0.7f,0};

    for (size_t i=0;i<N;i++){
        Vec4 p = mat_mul(&M, verts[i]);
        float d = light_dir.x*norms[i].x + light_dir.y*norms[i].y + light_dir.z*norms[i].z;
        if (d<0) d=0;
        light[i] = d*(p.x+p.y+p.z);
    }

    printf("%f\n", light[N-1]);

    free(verts);
    free(norms);
    free(light);
    return 0;
}
