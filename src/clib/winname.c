#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <libgen.h>
#include <string.h>
#include "winname.h"

#define MY_MAX_PATH 8192
MWP_EXPORT int get_gst_canary(void) {
  int stamp = -1;
  char *name = malloc(MY_MAX_PATH);
  if (name != NULL) {
    DWORD res = GetModuleFileNameA(NULL, name, MY_MAX_PATH);
    if (res > 0) {
      fputs(name, stdout);
      fputc('\n', stdout);
      char * dir = dirname(name);
      if(strstr(dir, "\\mwptools\\bin") != NULL) {
	  char *sname = malloc(MY_MAX_PATH);
	  if(sname != NULL) {
	    strcpy(sname, dir);
	    strcat(sname,"\\..\\share\\doc\\mwp-gstreamer\\canary");
	    FILE *fp = fopen(sname, "r");
	    if (fp != NULL) {
	      char buf[16];
	      size_t sz = fread(buf, sizeof(char), sizeof(buf), fp);
	      if(sz > 0) {
		stamp = atoi(buf);
	      }
	      fclose(fp);
	    }
	    free(sname);
	  }
	} else {
	  stamp = 0;
	}
      free(name);
    }
  }
  return stamp;
}
