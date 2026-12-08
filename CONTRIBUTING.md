# Contributing

## Development workflow

1. Run `make setup` once after cloning the repository.
2. Create a branch from `main`.
3. Make a focused change.
4. Run `make check` locally.
5. Commit the change with a clear message.
6. Open a pull request into `main`.

The installed pre-commit hook runs automatically before each commit. Do not use
`--no-verify` to bypass failed checks. GitHub Actions runs the same checks on
every pull request and push to `main`. Signed commits will be added in a later
phase.

## Local prerequisites

- Git
- Python 3.9 or newer
- `pre-commit` 4.0 or newer

Install `pre-commit` on macOS with `brew install pre-commit`, then bootstrap the
repository:

```shell
make setup
make check
```

## Branch naming

Use a short, descriptive branch name:

- `feature/<description>`
- `fix/<description>`
- `chore/<description>`
- `docs/<description>`

## Commit messages

Use an imperative summary and keep each commit focused. Conventional Commit
prefixes such as `feat:`, `fix:`, `docs:`, and `chore:` are encouraged.

## Pull requests

- Explain what changed and why.
- Keep pull requests small enough to review safely.
- Include testing evidence.
- Ensure the `Pre-commit checks` status check passes.
- Do not commit credentials, tokens, private keys, or generated secrets.
