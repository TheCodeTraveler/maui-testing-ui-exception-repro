using Foundation;
using Microsoft.Maui.Testing;

namespace Repro;

[Register("AppDelegate")]
public sealed class AppDelegate : MauiTestAppDelegate
{
    protected override MauiTestApp CreateMauiTestApp() => MauiProgram.CreateMauiTestApp();
}
