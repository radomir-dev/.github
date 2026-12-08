# .github

Organisation defaults for `radomir-dev`: default community files, reusable workflows, workflow templates, and the ruleset for `main`.

GitHub uses some of this by itself, and ignores the rest until someone applies it:

1. `CONTRIBUTING.md` is the default community file for every repository in the organisation that has none. The `.github` repository has to be public for GitHub to use it.
2. `.github/workflows/*.yml` are reusable workflows. They never run on their own; a repository calls them with `uses:`.
3. `workflow-templates/*.yml` show up under "New workflow" in every repository's Actions tab, once the workflow-templates files are on the default branch.
4. `rulesets/main.json` is inert. It is the request body for the ruleset; nothing is protected until `rulesets/apply.sh` runs.

## CI

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:

jobs:
  ci:
    uses: radomir-dev/.github/.github/workflows/ci.yml@main
    with:
      scripts: |
        lint
        typecheck
        test
```

`scripts` is a newline-separated list of npm scripts, run in order. `install` defaults to `npm ci` and `node-version` to `lts/*`.

## Pull request titles

```yaml
name: PR Title

on:
  pull_request:
    types: [opened, edited, reopened, synchronize]

jobs:
  pr-title:
    uses: radomir-dev/.github/.github/workflows/pr-title.yml@main
```

The check reports as `pr-title / pr-title`: the reusable workflow's name, then its job name, independent of the caller. That exact string is what the ruleset requires, so renaming the workflow or the job renames the required check. Anything that does not parse as a Conventional Commits title fails it.

## Site

```yaml
name: Site

on:
  push:
    branches: [main]
  public:
  workflow_dispatch:

jobs:
  site:
    uses: radomir-dev/.github/.github/workflows/site.yml@main
    with:
      build-command: npm run build
      output-dir: dist
```

1. `push` to `main` builds and publishes.
2. `public` is the private-to-public transition. While a repository is private the workflow still builds and uploads the `site` artifact, but there is no `gh-pages` branch to publish to: GitHub Pages is public-only on the free plan.
3. `workflow_dispatch` rebuilds on demand.
4. `BASE_PATH` is exported as `/<repository>/` because project sites are served from `https://radomir-dev.github.io/<repository>/`.
5. `radomir-dev.github.io` is the organisation site: it publishes from `master` at `/` and must not use this workflow.
6. Deploys force-push `gh-pages` (`force_orphan`), so any ruleset must stay scoped to `main`.
7. The deploy writes `.nojekyll`, which is required: a branch publishing source is otherwise run through Jekyll.
8. Pushes made with `GITHUB_TOKEN` do not trigger a Pages build, so the workflow requests one explicitly. If the publish succeeds and the site still shows old content, that step is the knob.

First run, per repository: the workflow creates the Pages site pointing at `gh-pages` if none exists. By hand:

```sh
gh api -X POST repos/radomir-dev/<repo>/pages \
  -f 'source[branch]=gh-pages' -f 'source[path]=/'
```

## Ruleset

`rulesets/main.json` blocks force pushes and deletions on `main`, requires a pull request, and requires the `pr-title / pr-title` check to pass. The bypass list is empty.

Merge strategy is deliberately not part of it: branches are merged with `--no-ff`, so squash-only would break the established history. Conventional Commits are enforced on the title, which is enough.

Apply it to every active repository, or to the ones named on the command line:

```sh
rulesets/apply.sh
rulesets/apply.sh ricochet-robots-bench demo-template
```

A repository needs a workflow providing the `pr-title / pr-title` check, or merges stay blocked. Add `ci` to `rulesets/main.json` once every repository runs it. Organisation-wide rulesets are a GitHub Team feature; this applies one repository at a time.

## Verification

```sh
gh api repos/radomir-dev/<repo>/pages --jq '{status, source}'
gh api repos/radomir-dev/<repo>/rulesets --jq '.[] | {name, enforcement}'
```
