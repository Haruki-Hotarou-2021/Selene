# Platform adapters

The shared platform boundary lives in `platform.h`. Platform-specific code
must remain inside its target directory; shared policy belongs in the Core.

## Current VFS layout

- Android: `android/vfs.c` remains a temporary RayMob compatibility adapter.
  Its replacement must use PhysicsFS for app-private filesystem roots and a
  dedicated Java/JNI SAF implementation for `content://` document trees.
  SAF URIs must never be passed to POSIX or PhysicsFS as ordinary paths.
- Windows, Linux and Web: `physfs_vfs.inc` supplies the shared PhysicsFS VFS
  implementation and is included by each platform's `platform.c`.
- Web: the PhysicsFS virtual filesystem still needs host persistence
  (IDBFS/OPFS synchronization) before durable storage can be claimed.

## File picker contract

`file_picker.h` defines a single-request asynchronous API. Windows and Linux
return native paths; Android must return persisted SAF URIs; Web can only
return browser-provided names/relative paths. Browser-selected bytes must be
copied into the virtual filesystem during Core integration.

The picker API is intentionally separate from the Core VFS so each platform
can be implemented and validated before Lua-facing integration.
