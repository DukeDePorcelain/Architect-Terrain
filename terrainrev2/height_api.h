#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
#ifdef _WIN32
#ifdef AT_BUILD
#define AT_API __declspec(dllexport)
#else
#define AT_API __declspec(dllimport)
#endif
#else
#define AT_API
#endif
enum ATStatus {
 AT_OK=0, AT_NOT_READY=1, AT_OUTSIDE=2, AT_UNVERIFIED=3, AT_CHANGED=4,
 AT_SEAM=5, AT_NO_HIT=6, AT_UNSUPPORTED=7, AT_BUDGET=8, AT_BAD_ARGUMENT=9, AT_BELOW_SURFACE=10
};
typedef struct ATPoint {double x,y,z,distance;} ATPoint;
typedef struct ATXY {double x,y;} ATXY;
#define AT_API_VERSION 0x00020000u
#define AT_MAX_BATCH 128u
// Out parameters must point to writable caller-owned storage. Untouched on error.
// BELOW_SURFACE is a fail-closed result for a terrain ray starting below ground.
// Only valid for the verified Trosky 1m LOD0 grid. No pointer to game memory returned.
AT_API uint32_t AT_GetHeight(double x,double y,double* out_z);
// At a verified quantization step the hit is on the ray at the seam,
// so its z can differ from AT_GetHeight(x,y) by the admitted step.
AT_API uint32_t AT_GetCursor(ATPoint* out_point);
AT_API uint32_t AT_GetStatus(void);
AT_API uint32_t AT_GetApiVersion(void);
// 1..128 points; one verified batch, up to 32 sectors. All-or-nothing;
// out_z[count] is not changed on failure. Valid caller-owned arrays required.
AT_API uint32_t AT_GetHeights(const ATXY* points,uint32_t count,double* out_z);
#ifdef __cplusplus
}
#endif
