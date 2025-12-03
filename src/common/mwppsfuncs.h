#include <mwpexport.h>

#ifndef WINDOWS
extern MWP_EXPORT int  parse_wstatus(int stst, int* wsts);
#else
extern MWP_EXPORT void *create_win_process(char *cmd, int flags, int *ipipe, int *spipe, int *epipe, uint32_t *pid);
extern MWP_EXPORT bool waitproc(void *h, int* sts);
extern MWP_EXPORT void proc_kill (int32_t pid);
extern MWP_EXPORT void winsuspend (int32_t pid);
extern MWP_EXPORT void winresume (int32_t pid);
#endif
extern MWP_EXPORT int* pid_from_name(const char *name, int *nlen);
