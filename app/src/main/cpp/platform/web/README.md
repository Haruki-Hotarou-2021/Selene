# Web platform adapter

The Web VFS is provided by the shared `../physfs_vfs.inc` backend and maps
to the Emscripten virtual filesystem. Browser persistence (IDBFS/OPFS sync)
must be configured by the Web host before this backend can be considered
durable.

`file_picker.c` uses the browser file input element and reports the selected
file name or relative directory entry. Browsers do not expose arbitrary local
filesystem paths; selected content must be copied into the virtual filesystem
by a future Core integration.
