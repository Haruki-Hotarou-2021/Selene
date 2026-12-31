# Web platform adapter

The Web VFS is provided by the shared `../physfs_vfs.inc` backend and maps
to the Emscripten virtual filesystem. Browser persistence (IDBFS/OPFS sync)
must be configured by the Web host before this backend can be considered
durable.

`file_picker.c` uses the browser file input element and reports the selected
file name or relative directory entry. Browsers do not expose arbitrary local
filesystem paths; selected content must be copied into the virtual filesystem
by a future Core integration.

## Notifications and actions

The Web adapter uses the browser Notification API. For action buttons, deploy
`selene-notifications-sw.js` from this directory at the Web application's
origin (or set the notification JSON field `service_worker_url` to its
same-origin URL). The worker must be served over HTTPS, except on localhost.
It forwards the selected action key and content action to the open Selene page.
If the worker is unavailable, the adapter falls back to ordinary browser
notifications; browser notification text replies are not part of the standard
Web Notifications API.
