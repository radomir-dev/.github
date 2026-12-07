# Contributing

1. Every change reaches `main` through a pull request. Direct pushes to `main` are not allowed.
2. The pull request title is a Conventional Commits message: `type(scope): subject`, where type is one of `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
3. A title that does not parse as Conventional Commits fails the `pr-title` check, and the ruleset keeps the pull request unmergeable while it fails.
4. Force pushes and branch deletions on `main` are never allowed.
5. Merge only after the repository's checks pass, and keep the merge commit: branches are merged with `--no-ff`.
6. Sites are published from the `gh-pages` branch by the `Site` workflow. Nothing is committed to `gh-pages` by hand.
