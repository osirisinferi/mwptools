#include <stdbool.h>
#include <stdint.h>

#include "mwpexport.h"

extern MWP_EXPORT int connect_bt_device (const char *dev, int* lasterr);

extern MWP_EXPORT void speech_set_api(char a);
extern MWP_EXPORT unsigned char get_speech_api_mask();
extern MWP_EXPORT int speech_init(const char *voice);
extern MWP_EXPORT void speech_say(const char *text);
extern MWP_EXPORT void speech_close(void);

#ifndef __WIN64
extern MWP_EXPORT __attribute__((weak)) const char *__progname;
#endif
extern MWP_EXPORT const char * get_build();
extern MWP_EXPORT const char * get_id();
extern MWP_EXPORT const char * get_build_host();
extern MWP_EXPORT const char * get_build_compiler();

extern MWP_EXPORT void start_cpu_stats();
extern MWP_EXPORT int end_cpu_stats(double *cpu0, double* cpu1);

extern MWP_EXPORT char** check_ports(int *nlen);
extern MWP_EXPORT int check_insert_name(char *s);
extern MWP_EXPORT int check_delete_name(char *s);

extern MWP_EXPORT int set_v6_dual_stack(int fd);
extern MWP_EXPORT int set_bin_mode(int m);

#define MWP_MISC_MWP_MAX_WP 60

typedef struct  __attribute__ ((__packed__))   {
  double et;
  uint16_t len;
  uint8_t dirn;
} _smwprawhdr_t;

#define MWP_RAW_HSIZE sizeof(_smwprawhdr_t)

typedef union  {
  _smwprawhdr_t s;
  uint8_t bytes[MWP_RAW_HSIZE];
} _mwprawhdr_t;

typedef union {
  uint32_t u;
  float f;
} _floatu_t;

typedef union {
  uint64_t u;
  double d;
} _doubleu_t;
