#include <stddef.h>
#include <stdlib.h>
#include <stdint.h>
#include "mwpexport.h"

extern MWP_EXPORT int open_serial(const char * name, int baudrate);
extern MWP_EXPORT ssize_t read_serial(int fd, unsigned char *buf, size_t buflen);
extern MWP_EXPORT ssize_t write_serial(int fd, unsigned char *buf, size_t buflen);
extern MWP_EXPORT void close_serial(int fd);
extern MWP_EXPORT void flush_serial(int fd);
extern MWP_EXPORT char *get_error_text(int dummy, char *pBuf, size_t bufSize);
extern MWP_EXPORT int set_fd_speed(int fd, int rate);
extern MWP_EXPORT int cf_pipe(int *fds);
extern MWP_EXPORT int get_error_number();
extern MWP_EXPORT int fionread(int fd, int *nb);
