/*
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * (c) Jonathan Hudson <jh+mwptools@daria.co.uk>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#define _DEFAULT_SOURCE

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <glib.h>
#include <gmodule.h>

#include "mwpexport.h"

#define API_NONE 0
#define API_PLATFORM 1

extern void __attribute__((weak)) mwp_log_message(const gchar *format, ...);

#ifdef WIN64
extern void sapi_say(char *t);
#elif defined(USE_ESPEAK)
static GModule *handle;

static inline gchar *m_module_build_path(const gchar *dir, const gchar *name) {
# ifdef __APPLE__
  char *mname;
  mname = malloc(strlen(name)+16);
  char *p = stpcpy(mname, "lib");
  p = stpcpy(p, name);
  stpcpy(p, ".dylib");
  return mname;
# else
  // Once GLIB actually documents the replacement, the pragmas can be removed
# pragma GCC diagnostic push
# pragma GCC diagnostic ignored "-Wdeprecated-declarations"
  return g_module_build_path(dir, name);
# pragma GCC diagnostic pop
# endif
}

#ifdef USE_ESPEAK_NG
#include <espeak-ng/speak_lib.h>
#else
#include <espeak/speak_lib.h>
#endif

typedef int (*espeak_synth_t)(const void *, size_t, unsigned int, espeak_POSITION_TYPE, unsigned int, unsigned int,
                              unsigned int *, void *);
typedef void (*espeak_synchronize_t)(void);
typedef int (*espeak_initialize_t)(espeak_AUDIO_OUTPUT, int, const char *, int);
typedef void (*espeak_setvoicebyname_t)(char *);

static espeak_synth_t ess;
static espeak_synchronize_t esh;

static int ep_init(char *voice) {
  int res = API_NONE;
  gchar *modname = NULL;

#ifdef USE_ESPEAK_NG
  modname = m_module_build_path(NULL, "espeak-ng");
#else
  modname = m_module_build_path(NULL, "espeak");
#endif
  if (modname) {
    handle = g_module_open(modname, G_MODULE_BIND_LAZY);
    if (handle) {
      espeak_initialize_t esi;
      if (g_module_symbol(handle, "espeak_Initialize", (gpointer *)&esi))
        res = (*esi)(AUDIO_OUTPUT_PLAYBACK, 0, NULL, 0);
      if (res != -1) {
        espeak_setvoicebyname_t esv;
        if (g_module_symbol(handle, "espeak_SetVoiceByName", (gpointer *)&esv))
          (*esv)(voice);
        if (g_module_symbol(handle, "espeak_Synth", (gpointer *)&ess) &&
            g_module_symbol(handle, "espeak_Synchronize", (gpointer *)&esh))
          res = API_PLATFORM;
      }
    } else {
      mwp_log_message(":DBG: failed to dlopen %s\n", modname);
    }
    g_free(modname);
  }
  return res;
}

static void ep_say(char *text) {
  (*ess)(text, strlen(text) + 1, 0, POS_CHARACTER, 0, espeakCHARS_AUTO, NULL, NULL);
  (*esh)();
}
#endif

MWP_EXPORT unsigned char get_speech_api_mask() {
  guchar api_mask = 0;
#if defined(USE_ESPEAK) || defined(WIN64)
  api_mask |= 1;
#endif
  return api_mask;
}

static int ss_init(char *v) { return 0; }

static void ss_say(char *t) { /*mwp_log_message ("null speech say %s\n", t);*/ }

static void ss_close(void) {}

static int (*_speech_init)(char *) = ss_init;
static void (*_speech_say)(char *) = ss_say;
static void (*_speech_close)(void) = ss_close;

#ifdef WIN64
MWP_EXPORT int sapi_init(char *voice) {
  return API_PLATFORM;
}
#endif

MWP_EXPORT void speech_set_api(unsigned char api) {
#ifdef WIN64
  if (api == 1) {
    _speech_init = sapi_init;
    _speech_say = sapi_say;
    return;
  }
#elif defined(USE_ESPEAK)
  if (api == 1) {
    _speech_init = ep_init;
    _speech_say = ep_say;
    return;
  }
#endif
}

MWP_EXPORT int speech_init(char *voice) {
  int res = (*_speech_init)(voice);
  if (res == API_NONE)
    _speech_say = ss_say;
  return res;
}

MWP_EXPORT void speech_say(char *text) { (*_speech_say)(text); }

MWP_EXPORT void speech_close(void) { (*_speech_close)(); }
