#include "events.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct SeleneEventListener
{
    SeleneEventListenerId id;
    char *event_name;
    SeleneEventCallback callback;
    void *user_data;
    struct SeleneEventListener *next;
} SeleneEventListener;

typedef struct SeleneEventDispatchEntry
{
    SeleneEventListenerId id;
    SeleneEventCallback callback;
    void *user_data;
} SeleneEventDispatchEntry;

static SeleneEventListener *s_listeners;
static SeleneEventListenerId s_next_listener_id = 1;
static int s_initialized;

static char *SeleneEventsDuplicate(const char *value)
{
    size_t length;
    char *copy;
    if (value == NULL) return NULL;
    length = strlen(value);
    copy = (char *)malloc(length + 1);
    if (copy != NULL) memcpy(copy, value, length + 1);
    return copy;
}

int SeleneEventsInitialize(void)
{
    if (s_initialized) return 1;
    s_listeners = NULL;
    s_next_listener_id = 1;
    s_initialized = 1;
    return 1;
}

void SeleneEventsShutdown(void)
{
    SeleneEventListener *listener = s_listeners;
    while (listener != NULL)
    {
        SeleneEventListener *next = listener->next;
        free(listener->event_name);
        free(listener);
        listener = next;
    }
    s_listeners = NULL;
    s_next_listener_id = 1;
    s_initialized = 0;
}

void SeleneEventsPump(void)
{
    /* Synchronous event dispatch has no queued work to pump yet. */
}

SeleneEventListenerId SeleneEventsSubscribe(
    const char *event_name,
    SeleneEventCallback callback,
    void *user_data)
{
    SeleneEventListener *listener;
    if (!s_initialized || event_name == NULL || event_name[0] == '\0' ||
        callback == NULL) return 0;

    listener = (SeleneEventListener *)calloc(1, sizeof(*listener));
    if (listener == NULL) return 0;
    listener->event_name = SeleneEventsDuplicate(event_name);
    if (listener->event_name == NULL)
    {
        free(listener);
        return 0;
    }

    listener->id = s_next_listener_id++;
    if (listener->id == 0) listener->id = s_next_listener_id++;
    listener->callback = callback;
    listener->user_data = user_data;
    listener->next = s_listeners;
    s_listeners = listener;
    return listener->id;
}

int SeleneEventsUnsubscribe(SeleneEventListenerId listener_id)
{
    SeleneEventListener **link = &s_listeners;
    if (!s_initialized || listener_id == 0) return 0;

    while (*link != NULL)
    {
        SeleneEventListener *listener = *link;
        if (listener->id == listener_id)
        {
            *link = listener->next;
            free(listener->event_name);
            free(listener);
            return 1;
        }
        link = &listener->next;
    }
    return 0;
}

int SeleneEventsEmit(
    const char *event_name,
    const void *payload,
    size_t payload_size)
{
    SeleneEventListener *listener;
    SeleneEventDispatchEntry *entries = NULL;
    size_t count = 0, index = 0;

    if (!s_initialized || event_name == NULL || event_name[0] == '\0' ||
        (payload == NULL && payload_size != 0)) return 0;

    for (listener = s_listeners; listener != NULL; listener = listener->next)
        if (strcmp(listener->event_name, event_name) == 0) count++;

    if (count == 0) return 1;
    if (count > SIZE_MAX / sizeof(*entries)) return 0;
    entries = (SeleneEventDispatchEntry *)malloc(count * sizeof(*entries));
    if (entries == NULL) return 0;

    for (listener = s_listeners; listener != NULL && index < count; listener = listener->next)
    {
        if (strcmp(listener->event_name, event_name) != 0) continue;
        entries[index].id = listener->id;
        entries[index].callback = listener->callback;
        entries[index].user_data = listener->user_data;
        index++;
    }

    /*
     * Snapshotting protects iteration from list mutations. Re-check each ID
     * before dispatch so an earlier callback can unsubscribe a later listener,
     * or shut down the bus, without that stale callback being invoked.
     */
    for (index = 0; index < count; ++index)
    {
        SeleneEventListener *current;
        int still_subscribed = 0;

        if (!s_initialized) break;

        for (current = s_listeners; current != NULL; current = current->next)
        {
            if (current->id == entries[index].id)
            {
                still_subscribed = 1;
                break;
            }
        }

        if (still_subscribed)
            entries[index].callback(event_name, payload, payload_size, entries[index].user_data);
    }

    free(entries);
    return 1;
}
