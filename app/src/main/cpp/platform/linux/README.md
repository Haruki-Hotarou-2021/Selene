# Linux platform adapter

The Linux VFS is provided by the shared `../physfs_vfs.inc` backend and
uses PhysicsFS for local storage. `file_picker.c` launches Zenity without a
shell, captures its output asynchronously, and supports file, save-file and
directory selection. Zenity must be installed on the host desktop.

A future desktop packaging pass may add GTK/KDE native backends while keeping
the common picker contract unchanged.
