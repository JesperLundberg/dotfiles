# Time, schedulers and SQLite (NUnit)

- Inject `TimeProvider` into anything that reads the clock or delays, and test with `Microsoft.Extensions.TimeProvider.Testing`'s `FakeTimeProvider`. It cannot move backwards: start the clock before every timestamp the test stores (a helper like `NewClock()` that starts days earlier), then `SetUtcNow`/`Advance` forward.
- A worker that re-arms its timer asynchronously races a test that calls `Advance` once: the timer may not exist yet, so the advance is lost. Advance in small steps inside a loop that waits (real time, ~50 ms) for the fake collaborator's run signal, with a bounded iteration count. Assert "did NOT run" with a short real-time `WaitAsync(timeout)` that returns false.
- To test early-wake or double-run guards, wrap the `FakeTimeProvider` in a `TimeProvider` subclass whose `CreateTimer` shortens `dueTime`. Mutate the guard once to confirm the test fails without it, then revert.
- Use fake collaborators that count runs and release a `SemaphoreSlim` per call, plus a stub `IHostApplicationLifetime`, to test `BackgroundService` loops without HTTP.
- For SQLite-backed code, keep all schema-aware assertions in one `TestDatabase : IDisposable` helper (temp file, read helpers, `ClearAllPools()` + delete `file*` on dispose) rather than raw SQL in each test. Test atomicity by installing a `BEFORE DELETE ... RAISE(ABORT)` trigger and asserting nothing changed.
- `FakeHandler` that records `request.RequestUri` should store `AbsoluteUri`; `ToString()` unescapes `%20` and makes URL-escaping assertions fail.
- Use `TimeZoneInfo.FindSystemTimeZoneById("Europe/Stockholm")` for DST cases: assert the offset of a slot on the other side of a transition and the 23-hour day.
