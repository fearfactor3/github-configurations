# Shared GitHub setup

Workflows that my repositories call, and files that they copy.

## Pull request title

Checks that the title follows [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) and has at most 72 characters. Add this to a repository as `.github/workflows/pr-title.yml`:

```yaml
name: Pull request title

on:
  pull_request:
    types: [opened, synchronize, reopened, edited]

permissions: {}

jobs:
  title:
    permissions:
      pull-requests: read
    uses: fearfactor3/github-configurations/.github/workflows/pr-title.yml@<commit> # main, <date>
```

To limit the scopes, add this below `uses`:

```yaml
    with:
      require-scope: true
      scopes: |
        network
        eks
```

The types are `feat`, `fix`, `build`, `ci`, `docs`, `style`, `refactor`, `perf`, `test`, `chore` and `revert`.

## Pull request label

Adds a label with the type in the title, such as `feat`, `ci` or `docs`, and swaps it when the title changes. It creates a missing label, keeps labels that a person added, and skips pull requests from forks. If another workflow also adds labels named after a type, the two can undo each other, because GitHub shows both as `github-actions[bot]`. Add this job to the `pr-title.yml` file above:

```yaml
  label:
    permissions:
      pull-requests: write
    uses: fearfactor3/github-configurations/.github/workflows/pr-label.yml@<commit> # main, <date>
```

## Node.js tests

Runs `npm ci` and `npm test`. Add this to a repository as `.github/workflows/test.yml`:

```yaml
name: Test

on:
  pull_request:

permissions: {}

jobs:
  test:
    permissions:
      contents: read
    uses: fearfactor3/github-configurations/.github/workflows/node-test.yml@<commit> # main, <date>
    with:
      node-version: "24"
```

## Pull request template

Copy `.github/pull_request_template.md` to the same path in a repository. GitHub does not share it from here on its own.

## Versions

Replace `<commit>` with the full ID of the commit to use, and `<date>` with its date. To get the latest:

```sh
gh api repos/fearfactor3/github-configurations/commits/main --jq '.sha + " " + .commit.committer.date'
```

A change here reaches a repository only when that repository updates the commit in its own file.

This repository is public, so keep secrets and internal names out of it.
