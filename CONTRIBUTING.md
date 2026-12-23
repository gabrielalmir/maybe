# Contributing

Thank you for helping improve Maybe. This project is intended to remain small, predictable, and compatible with legacy PHP environments.

## Development Setup

Requirements:

- PHP `>=7.4`.
- Composer.

Install dependencies:

```bash
composer install
```

## Running Checks

Format the code (CI runs `composer format:check`):

```bash
composer format
```

Run static analysis:

```bash
composer lint
```

Run the test suite:

```bash
composer test
```

Run async-specific tests:

```bash
composer test:async
```

## Pull Request Expectations

Pull requests should:

- Use a [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) title in English, such as `fix(schema): reject empty keys`. CI checks it.
- Explain the problem being solved.
- Keep changes focused and reviewable.
- Avoid public API changes unless clearly justified.
- Preserve Composer autoload behavior.
- Avoid mandatory framework-specific dependencies.
- Include tests for every behavior change, and documentation updates when needed.

## Documentation Expectations

Documentation should be practical, PHP 7.4-compatible, and friendly to legacy application teams. Examples should avoid PHP 8-only syntax and should not overpromise framework integration.

## Backward Compatibility

Maybe must continue to support PHP `>=7.4`. Changes should preserve CodeIgniter 3 compatibility and avoid breaking existing use of `Option`, `Result`, `Schema`, `DTO`, and `Async`.

## Test Changes

Test changes should be reviewed carefully. Avoid weakening tests simply to make a change pass. If a test must change, explain what behavior changed and why the new expectation is correct.
