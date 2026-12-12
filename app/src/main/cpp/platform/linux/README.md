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

Install at least one of these desktop dialog utilities on the target Linux
system. If none is available, the picker request will fail instead of silently
pretending that a folder was selected.

The picker contract remains asynchronous and is shared with NoGame.lua.
