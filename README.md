# Microsoft.Maui.Testing on Mac Catalyst: a test run passes after an unhandled exception on the UI thread

An unhandled exception on the UI thread doesn't end a `mauitest` app on Mac Catalyst, so `dotnet test` reports `Passed!` and returns 0.
The same exception on a new thread fails the run.

Issue: https://github.com/dotnet/maui-labs/issues/1130

## Run it

With .NET SDK 11.0.100, workload set 11.0.101.1 (`dotnet workload install maui-maccatalyst`) and Xcode 27.2:

```bash
dotnet test
```

**Expected:** not 0, with the exception.

**Actual:** `Test run summary: Passed!`, 2 succeeded, exit code 0.

## What is here

- `dotnet new mauitest` from Microsoft.Maui.Testing.Templates 0.1.0-preview.19.26623.4, trimmed to Mac Catalyst.
  .NET MAUI is pinned to 11.0.20, because the template's default version doesn't restore.
- `Test1.cs`: one test throws on the UI thread. One throws in an `async void` method on the UI thread.
- `fix.patch`: one statement in `Platforms/MacCatalyst/Program.cs`.
- `repro.sh`: the three jobs of [the workflow](.github/workflows/repro.yml).
  - `bug` passes while the bug is there.
  - `control` throws on a new thread, and the run fails.
  - `fix` applies the patch, and the run fails.

## Workaround

Add this before `UIApplication.Main` in `Platforms/MacCatalyst/Program.cs`:

```csharp
ObjCRuntime.Runtime.MarshalManagedException += (_, e) => e.ExceptionMode = ObjCRuntime.MarshalManagedExceptionMode.Abort;
```

Or set this in `Repro.csproj`:

```xml
<MarshalManagedExceptionMode>abort</MarshalManagedExceptionMode>
```
