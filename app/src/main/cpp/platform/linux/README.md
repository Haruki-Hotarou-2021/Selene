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
