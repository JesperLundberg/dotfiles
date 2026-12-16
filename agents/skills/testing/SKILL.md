---
name: testing
description: Use when writing, adding, refactoring or fixing C# unit or integration
  tests (NUnit), adding test coverage, or reviewing test structure.
---

# Testing Convention (C#)

Use these conventions when adding or refactoring tests:

1. Use the nearest existing test folder and neighboring test classes as the primary layout reference.
2. Follow the existing project structure. If tests are organized by namespace, mirror the namespace structure in the test folders and files. Otherwise, organize tests by the production type or feature they cover.
3. Create one test class file for each production method or focused operation being tested. Name the file and class after that method or operation.
4. Give each test method an explicit Arrange, Act, Assert structure, separated by `// arrange`, `// act`, and `// assert` comments.
5. Keep each test focused on one behavior or contract. Use separate test methods for distinct outcomes, including validation failures and edge cases.
6. Never copy `internal` from neighboring test classes: the user never uses `internal`. Declare test classes and helpers `public` (see `csharp-code-style`), and convert existing `internal` test classes when you touch the project.
7. Reuse the project's existing test framework, assertions, fixtures, and naming conventions. Do not introduce a new test framework or style for an isolated test.
7. Put shared fixture creation, setup, and cleanup in a non-test helper when it is used by multiple test classes.
8. Unit tests should isolate the subject under test from external systems. Integration tests should use the repository's configured integration-test infrastructure and clean up every resource they create, preferably in a `finally` block.
9. Add or update tests whenever behavior, public contracts, persistence mappings, validation, or error handling changes.

## Example

```csharp
[TestFixture]
public class CreateOrderTests
{
    [Test]
    public async Task Returns_validation_error_when_quantity_is_zero()
    {
        // arrange
        var sut = new OrderService(new FakeOrderRepository());
        var request = new CreateOrderRequest { Quantity = 0 };

        // act
        var result = await sut.CreateAsync(request);

        // assert
        Assert.That(result.IsSuccess, Is.False);
    }
}
```

The example shows layout only. Match the project's actual naming and assertion style.

## Mocking Azure SDK clients (Moq)

- Azure SDK clients (`BlobServiceClient`, `BlobClient`, `DataLakeFileClient`, ...) have protected parameterless constructors and virtual methods, so `new Mock<BlobClient>()` works. Mock the chain (`service -> container/filesystem -> directory -> file/blob`) explicitly.
- Mock the exact overload the production code calls. `OpenReadAsync(cancellationToken: ct)` binds to the `(long position, int? bufferSize, BlobRequestConditions, CancellationToken)` overload, not the `BlobOpenReadOptions` one; a setup on the wrong overload silently returns null and shows up as a null argument in a later `Verify`.
- `BlobClient.DownloadContentAsync(ct)` returns `Response<BlobDownloadResult>`: build it with `Response.FromValue(BlobsModelFactory.BlobDownloadResult(BinaryData.FromString("x")), Mock.Of<Response>())`.
- To assert what was uploaded, `Setup(UploadAsync(It.IsAny<Stream>(), true, ct)).Callback<Stream, bool, CancellationToken>((stream, _, _) => uploaded = new StreamReader(stream).ReadToEnd())` and assert the captured string, rather than verifying a stream instance.
- Return `Response.FromValue(value, Mock.Of<Response>())` for `Response<T>` results.
- Mark non-capturing lambdas `static` (IDE0320), including Moq `Setup`/`Verify` expression lambdas: `Setup(static c => c.GetFileSystemClient(Const))` compiles. The hint is silent-severity, so neither `dotnet build` nor `dotnet format --severity info` shows it; ask for the file/line or scan `=>` yourself. Lambdas capturing locals or `this` (e.g. `Fixture`) cannot be static.
- Name lambda parameters after what they are (`fileClient`, `blobClient`, `serviceClient`, `factory`, `log`), never single letters. Avoid names equal to an enclosing local (`logger`, `loggerFactory`): that does not compile.
- After renaming, re-wrap lines over ~100 columns the way the repo formatter does (`.Setup(static x =>` newline body newline `)`), and re-read multi-line patches: the fuzzy patch matcher can mis-indent blocks.

## Multiple assertions

- When a test has several NUnit `Assert.That` checks, wrap them in `using (Assert.EnterMultipleScope()) { ... }` (NUnit 4.2+), not the older `Assert.Multiple(() => ...)` lambda. Moq `Verify` calls are not NUnit assertions; keep them outside the scope.
- To assert a log call, mock `ILogger` and `ILoggerFactory.CreateLogger(string)`, then `Verify` `l.Log(LogLevel.X, It.IsAny<EventId>(), It.IsAny<It.IsAnyType>(), null, It.IsAny<Func<It.IsAnyType, Exception?, string>>())`. `LoggerMessage`-generated loggers call `IsEnabled` first and need it mocked to true; plain `_logger.LogWarning(...)` extension calls do not.
- Put the mocked client chain in a shared fixture class (`*Fixture.cs`) with helpers like `SourceDownloadFails(RequestFailedException)` and a `CreateException(status, errorCode)` factory; one test class per operation uses it. Cover distinct error codes separately (e.g. `BlobNotFound` vs `ContainerNotFound` when only the first is handled).

## Time, schedulers and SQLite (NUnit)

- Inject `TimeProvider` into anything that reads the clock or delays, and test with `Microsoft.Extensions.TimeProvider.Testing`'s `FakeTimeProvider`. It cannot move backwards: start the clock before every timestamp the test stores (a helper like `NewClock()` that starts days earlier), then `SetUtcNow`/`Advance` forward.
- A worker that re-arms its timer asynchronously races a test that calls `Advance` once: the timer may not exist yet, so the advance is lost. Advance in small steps inside a loop that waits (real time, ~50 ms) for the fake collaborator's run signal, with a bounded iteration count. Assert "did NOT run" with a short real-time `WaitAsync(timeout)` that returns false.
- To test early-wake or double-run guards, wrap the `FakeTimeProvider` in a `TimeProvider` subclass whose `CreateTimer` shortens `dueTime`. Mutate the guard once to confirm the test fails without it, then revert.
- Use fake collaborators that count runs and release a `SemaphoreSlim` per call, plus a stub `IHostApplicationLifetime`, to test `BackgroundService` loops without HTTP.
- For SQLite-backed code, keep all schema-aware assertions in one `TestDatabase : IDisposable` helper (temp file, read helpers, `ClearAllPools()` + delete `file*` on dispose) rather than raw SQL in each test. Test atomicity by installing a `BEFORE DELETE ... RAISE(ABORT)` trigger and asserting nothing changed.
- `FakeHandler` that records `request.RequestUri` should store `AbsoluteUri`; `ToString()` unescapes `%20` and makes URL-escaping assertions fail.
- A public test class cannot have `[TestCase]` parameters of a less-accessible production type (CS0051). Make the production type `public` (this user avoids `internal`; see `csharp-code-style`).
- Use `TimeZoneInfo.FindSystemTimeZoneById("Europe/Stockholm")` for DST cases: assert the offset of a slot on the other side of a transition and the 23-hour day.

## Lua

For Lua (e.g. Neovim config), follow the existing test setup if one exists. Do not add a test framework to a config repo unless asked.
