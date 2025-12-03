#include <MQTTClient.h>

#include "mwpexport.h"

extern MWP_EXPORT MQTTClient paho_wrapper_setup(const char *server, const char *cafile);
extern MWP_EXPORT int paho_wrapper_subscribe(MQTTClient client, const char *topic);
extern MWP_EXPORT int paho_wrapper_unsubscribe(MQTTClient client, const char *topic);
extern MWP_EXPORT void paho_wrapper_disconnect(MQTTClient client);
extern MWP_EXPORT void paho_wrapper_cleanup(MQTTClient client);
extern MWP_EXPORT int paho_wrapper_poll_message(MQTTClient client, char **str);
extern MWP_EXPORT int paho_wrapper_last_error(void);
