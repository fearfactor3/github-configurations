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
    uses: fearfactor3/github-configurations/.github/workflows/pr-title.yml@v1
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
    uses: fearfactor3/github-configurations/.github/workflows/node-test.yml@v1
    with:
      node-version: "24"
```

## Pull request template

Copy `.github/pull_request_template.md` to the same path in a repository. GitHub does not share it from here on its own.

## Changing a workflow

Repositories call the `v1` tag, so a change reaches them only when the tag moves:

```sh
git tag -f v1 && git push -f origin v1
```

If a change would break the repositories that call it, use a new tag, such as `v2`, and update them one by one.

This repository is public, so keep secrets and internal names out of it.
