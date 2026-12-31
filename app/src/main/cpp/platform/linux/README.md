# Linux platform adapter

The Linux VFS is provided by the shared `../physfs_vfs.inc` backend and
uses PhysicsFS for local storage. The desktop folder picker is connected to
the Core VFS API and returns a native directory path. The selected game folder
is mounted as the `external` storage, while the dedicated `user` storage
remains separate.

The picker launches an available graphical dialog without invoking a shell.
Supported backends, in preference order, are:

- Zenity
- KDialog
- YAD
- Qarma
- Python 3 with Tkinter (fallback)

Selene detects an installed backend before accepting the request. If none is
available, it reports the missing dependency in the application log and on
the No Game screen. The picker runs in its own process group so cancellation
also terminates helper processes. The folder selection remains asynchronous
and is mounted as the VFS `external` storage.

The picker contract remains asynchronous and is shared with NoGame.lua.

## Storage and launch behavior

Linux desktop builds keep writable data under `$XDG_DATA_HOME/selene` when
`XDG_DATA_HOME` is an absolute path, or under
`~/.local/share/selene` otherwise:

- `internal`: private application data
- `external`: the selected or explicitly launched game directory
- `user`: persistent user data, kept separate from the game directory
- `assets`: bundled, read-only application assets

The executable accepts a game directory or Lua file as its first argument.
For example: `selene /path/to/game` or `selene /path/to/game/main.lua`.
The AppImage package stores its bundled assets under
`usr/share/selene/assets`; unpackaged desktop builds keep them beside the
executable in `assets/`.

The x86_64 workflow publishes a standalone `Selene-x86_64.AppImage` artifact.
It can be launched directly and forwards file or directory arguments to Selene.

## Desktop notifications

Notifications and toasts use `notify-send` and the active
`org.freedesktop.Notifications` daemon. The adapter maps title, body, icon,
timeout, urgency, replacement IDs, content actions, and up to eight action
buttons. When multiple actions are supplied, the selected action key is
available through the shared notification-action consume function.

The Freedesktop notification protocol has no portable inline text-reply
mechanism. Linux therefore reports no notification replies. Toast placement
and colors are controlled by the desktop notification daemon rather than by
the application.
