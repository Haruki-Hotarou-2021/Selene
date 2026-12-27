# Windows platform adapter

The Windows VFS is provided by the shared `../physfs_vfs.inc` backend and
uses PhysicsFS for local storage. `file_picker.c` implements the native
Windows common-file-dialog adapter through IFileDialog.

The build system must link `ole32`, `shell32`, and `uuid` when the Windows
toolchain is enabled. The picker currently supports one modal request at a
time; the result is exposed through the common asynchronous poll contract.
