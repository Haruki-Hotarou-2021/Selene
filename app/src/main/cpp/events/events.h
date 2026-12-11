#ifndef SELENE_EVENTS_H
#define SELENE_EVENTS_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef unsigned long long SeleneEventListenerId;
typedef void (*SeleneEventCallback)(
    const char *event_name,
    const void *payload,
    size_t payload_size,
    void *user_data
);

/* Event dispatch is synchronous and must be called from the Core thread. */
int SeleneEventsInitialize(void);
void SeleneEventsShutdown(void);
void SeleneEventsPump(void);

SeleneEventListenerId SeleneEventsSubscribe(
    const char *event_name,
    SeleneEventCallback callback,
    void *user_data
);
int SeleneEventsUnsubscribe(SeleneEventListenerId listener_id);
int SeleneEventsEmit(
    const char *event_name,
    const void *payload,
    size_t payload_size
);

#ifdef __cplusplus
}
#endif

#endif /* SELENE_EVENTS_H */
