# Windows platform adapter

The Windows VFS is provided by the shared `../physfs_vfs.inc` backend and
uses PhysicsFS for local storage. `file_picker.c` implements the native
Windows common-file-dialog adapter through IFileDialog.

The build system must link `ole32`, `shell32`, and `uuid` when the Windows
toolchain is enabled. The picker currently supports one modal request at a
time; the result is exposed through the common asynchronous poll contract.

## Desktop notifications

The adapter currently uses the Windows Shell notification-area balloon API
as a compatibility path. It maps title, body, timeout, and priority. A
notification click dispatches its content action; when multiple action
buttons are supplied, the click opens a native menu so the user can choose
the action. Notification permission is not separately requested by this API.

The legacy balloon API does not provide inline text replies, rich images, or
modern Windows toast action buttons. These features require a packaged
AppUserModelID/WinRT toast integration and are not exposed by this adapter.
