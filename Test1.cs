namespace Repro;

[TestClass]
public sealed class Test1
{
    [TestMethod]
    public async Task Throws()
    {
#if THROW_ON_NEW_THREAD
        new Thread(ThrowUnhandled).Start();
#else
        MainThread.BeginInvokeOnMainThread(ThrowUnhandled);
#endif
        await Task.Delay(3000);
    }

#if !THROW_ON_NEW_THREAD
    [TestMethod]
    public async Task ThrowsInAnAsyncVoid()
    {
        await MainThread.InvokeOnMainThreadAsync(ThrowLater);
        await Task.Delay(3000);
    }

    static async void ThrowLater()
    {
        await Task.Delay(100);
        ThrowUnhandled();
    }
#endif

    static void ThrowUnhandled() => throw new InvalidOperationException("This exception is not handled.");
}
