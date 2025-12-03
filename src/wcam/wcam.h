#include <mwpexport.h>

typedef struct {
  char *dspname;
  char *devname;
} cam_dev_t;

#ifdef __cplusplus
extern "C" {
#endif
  MWP_EXPORT extern cam_dev_t * get_cameras(int*res, int *nlen);
  MWP_EXPORT extern void cam_dev_destroy(cam_dev_t *c);
  MWP_EXPORT extern void cam_dev_copy(cam_dev_t *d, cam_dev_t *s);
#ifdef __cplusplus
}
#endif
