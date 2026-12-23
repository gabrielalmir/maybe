# Maybe

Small, dependency-light PHP library (`>=7.4`, including Windows and CodeIgniter 3) with five primitives: `Option<T>`, `Result<T, E>`, `Schema`, `DTO`, `Async`. Every change reaches downstream consumers, so prefer small, reversible edits.

## Commands

- Install: `composer install`
- Lint (PHPStan level 6): `composer lint`
- Tests (Pest 1.x): `composer test` (one file: `vendor/bin/pest --configuration phpunit.xml.dist tests/Option/OptionTest.php`)
- Async tests: `composer test:async`
- Audit: `composer audit` and `cd website && npm audit`
- Docs site: `cd website && npm ci && npm run docs:build`

PHP may be missing locally: check `which php`. If something cannot run, say so instead of claiming it passes. On PHP 8+, CI also runs `composer update opis/closure --with-all-dependencies`; do not commit the resulting lockfile, which must stay installable on 7.4.

## Structure

- `src/Option/`, `src/Result/`: `Some`/`None`, `Ok`/`Err`; `src/Schema/`: validation; `src/DTO/`: Schema-to-object bridge
- `src/Async/`: `proc_open` concurrency; `src/Async.php`, `src/Async_future.php`: global aliases for CI3
- `src/functions.php`, `src/async_helpers.php`: auto-loaded global helpers
- `tests/<Module>/`: Pest; `tests/Async/run.php`: standalone async runner; `examples/`: runnable scripts
- `docs/` (long-form guides) and `website/` (VitePress) are separate content: change only the one the task is about

Code, tests, commits and PRs follow the `code-standards` skill: Conventional Commits in English and a test for every behavior change. Before a PR, run `composer format` (PHP-CS-Fixer), `composer lint` (PHPStan), `composer test` (Pest) and `composer test:async`.

## Hard constraints

- PHP 7.4 syntax only: no constructor promotion, enums, `match` expressions, named arguments, readonly or union types.
- `opis/closure` is the only mandatory runtime dependency. Anything else is `suggest` or dev-only: no framework, HTTP client or database driver.
- Keep public APIs backward compatible unless the task asks for a break; then call it out and update `CHANGELOG.md`.
- Schema modifiers and `ValidationErrorBag` methods return new instances; never mutate `$this`.
- `Some` cannot hold `null`: `Option::fromNullable(null)` and a `Some::map()` returning `null` become `None`, without throwing.

## Conventions

- `declare(strict_types=1);` in every PHP file; `final class` unless it is an abstract base; static closures when `$this` is unused.
- Read sibling classes first: a public method on `Option`/`Result` needs both subclasses (or a default via `match()`).
- Keep PHPDoc generics (`@template`, `@return Option<U>`) consistent; PHPStan relies on them.
- Tests: `it('description', function (): void { ... })`, static closures, `PHPUnit\Framework\Assert`.
- Comments explain why, never what.
- Website: English in `website/*.md`, Portuguese in `website/pt/`; update both. Theme tokens live in `website/.vitepress/theme/styles/tokens.css`; override new `--vp-*` colors in both `:root` and `.dark`.

### Object Calisthenics (`src/`)

No linter enforces this; use it as the review checklist.

1. One level of indentation per method; extract private methods or collaborators (`StringSchema` → `TextLength`/`TextFormat`).
2. No `else`: guard clauses, early returns, or `match()` on Option/Result.
3. Wrap related primitives in a value object (`Path`, `Reason`, `DateBounds`).
4. First-class collections: a class wrapping an array holds nothing else (`ValidationErrorBag`).
5. No getters: objects render themselves (`describedAs()`, `summary()`). `unwrap()` is core API, not a getter.
6. At most two instance variables per class.
7. Small entities, no abbreviations.

Deliberate exceptions, do not "fix": fluent Maybe chains (`->map()->andThen()->match()`), and `toArray()` as the serialization boundary.

## Rules

- No Claude or other AI attribution in commits, PRs or code comments.
- Never delete or weaken a test to make a change pass. Fix the code, or explain in the PR why the expectation was wrong.
- PRs touching `tests/` or `phpunit.xml.dist` need the `test-change` label (CI gate). Mention it in the PR; do not route around it.
- Never raise the `ignoreErrors` counts in `phpstan.neon.dist`; fix the type instead.
- Leave merging to the maintainer. Major dependency updates go in their own PR.

## Lessons

- 2026-12-23: PHPStan 2 was merged with lint failing, which turned every later PR red → merge dependency updates only with CI green.
- A CSS token overridden only in `:root` leaked into dark mode → always override in `:root` and `.dark`.
