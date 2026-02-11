#if !defined(MWP_EXTERN)
#if (defined(_WIN32) || defined(__CYGWIN__)) && !defined(MWP_STATIC_LIBS)
#  define MWP_EXPORT __declspec(dllexport)
#elif __GNUC__ >= 4
#  define MWP_EXPORT __attribute__((visibility("default")))
#else
#  define MWP_EXPORT
#endif
#endif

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
  MWP_EXPORT extern void sapi_say(char *t);
#ifdef __cplusplus
}
#endif
