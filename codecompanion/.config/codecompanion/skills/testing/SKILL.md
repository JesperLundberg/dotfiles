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
6. Reuse the project's existing test framework, assertions, fixtures, and naming conventions. Do not introduce a new test framework or style for an isolated test.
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

## Lua

For Lua (e.g. Neovim config), follow the existing test setup if one exists. Do not add a test framework to a config repo unless asked.
