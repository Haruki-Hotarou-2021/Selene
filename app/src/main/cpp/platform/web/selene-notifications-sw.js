/* Selene notification action bridge.
 * Deploy this file on the same origin as the Web application. */
self.addEventListener("notificationclick", event => {
    const notification = event.notification;
    const data = notification && notification.data ? notification.data : {};
    const action = event.action || data.seleneContentAction || "open";
    const shouldOpen = data.seleneOpenApp !== false;
    const message = {
        source: "selene-notification-action",
        id: notification ? String(notification.tag || "") : "",
        action: String(action)
    };
    if (notification) notification.close();
    event.waitUntil((async () => {
        const windows = await self.clients.matchAll({ type: "window", includeUncontrolled: true });
        const client = windows.length ? windows[0] : null;
        if (client) {
            client.postMessage(message);
            if (shouldOpen && typeof client.focus === "function") await client.focus();
        } else if (shouldOpen) {
            const target = new URL(data.seleneUrl || "./", self.location.href);
            target.searchParams.set("selene_notification_action", String(action));
            target.searchParams.set("selene_notification_id", message.id);
            await self.clients.openWindow(target.toString());
        }
    })());
});
