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
    uses: fearfactor3/github-configurations/.github/workflows/pr-title.yml@<commit> # main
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
    uses: fearfactor3/github-configurations/.github/workflows/pr-label.yml@<commit> # main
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
    uses: fearfactor3/github-configurations/.github/workflows/node-test.yml@<commit> # main
    with:
      node-version: "24"
```

## Pre-commit

Runs the hooks in `.pre-commit-config.yaml` on the files that a pull request or squash merge changes, then scans the full history for secrets. Add this to a repository as `.github/workflows/lint.yml`:

```yaml
name: Lint

on:
  pull_request:
  # Pull requests can only read caches that were saved on main or by themselves
  push:
    branches: [main]

permissions: {}

jobs:
  pre-commit:
    permissions:
      contents: read
    uses: fearfactor3/github-configurations/.github/workflows/pre-commit.yml@<commit> # main
```

If the repository uses the `go` hook, add this below `uses`:

```yaml
    with:
      go-version: "1.26"
```

Use the same commit here and for the hooks in `.pre-commit-config.yaml`. The workflow installs the tools of the `go`, `python` and `rego` hooks before it saves its cache, and older hooks would check every file at that point instead.

The workflow needs the `betterleaks-history` hook from [Standard linting](#standard-linting), and fails without it.

`no-commit-to-branch` is skipped, because it only makes sense before a commit.

## Image scan

Scans every image that a Kubernetes file names with Trivy. It fails on high or critical vulnerabilities that have a fix, so a failure means that there is a newer version to move to. Add this to a repository as `.github/workflows/image-scan.yml`:

```yaml
name: Image scan

on:
  schedule:
    - cron: "17 6 * * 1" # Mondays
  pull_request:
    paths:
      - base/deployment.yaml
  workflow_dispatch:

permissions: {}

jobs:
  scan:
    permissions:
      contents: read
    uses: fearfactor3/github-configurations/.github/workflows/image-scan.yml@<commit> # main
    with:
      manifest: base/deployment.yaml
```

It can scan public images only. In a public repository, GitHub turns off the schedule after 60 days without activity.

## Standard linting

The checks that every repository shares. `.pre-commit-config.yaml` lists them, and `.github/linters` holds their rules:

| Check | Covers |
| --- | --- |
| pre-commit-hooks | File syntax, whitespace, large files, private keys, branch names |
| yamllint | YAML style |
| markdownlint | Markdown style, with lines of up to 500 characters |
| actionlint, zizmor | Errors and security problems in workflows |
| betterleaks | Secrets, in staged changes and in the full history |
| conventional-pre-commit | Commit messages |

To use them, start the `.pre-commit-config.yaml` of a repository with this, and add only the hooks that are specific to that repository:

```yaml
default_install_hook_types: [pre-commit, commit-msg]
repos:
  - repo: https://github.com/fearfactor3/github-configurations
    rev: <commit>  # main
    hooks:
      - id: standard
      - id: commit-message
      - id: betterleaks-history
```

Add the hooks for the languages and tools that the repository uses, below `standard`:

| Hook | Runs | Needs |
| --- | --- | --- |
| `go` | golangci-lint, on what changed since `main` | Go, and `go-version` in the [pre-commit workflow](#pre-commit) |
| `docker` | hadolint | Docker |
| `python` | ruff check and ruff format | |
| `kustomize` | `kustomize build` on every folder in `overlays/` | kustomize |
| `tofu` | tofu fmt, and tflint with the AWS rules | OpenTofu and tflint |
| `rego` | regal, which also checks the formatting | |
| `trivy` | Trivy misconfiguration scan of the whole repository | Trivy |

The pre-commit workflow installs OpenTofu, tflint and Trivy when the config lists their hooks.

Do not copy the rule files. The hooks use the ones in this repository. Settings that depend on the code, such as the ruff rules in `pyproject.toml`, `.regal/config.yaml` and `.trivyignore`, stay in each repository.

- To require scopes in commit messages, leave out `commit-message` and add `conventional-pre-commit` with its own `args`.
- To skip one check for one commit, use its own ID, such as `SKIP=yamllint git commit`.
- To allow a value that is not a secret, such as a password in an example, add its fingerprint to `.betterleaksignore`: `printf '%s' '<value>' | shasum -a 256 | cut -d ' ' -f 1`. Never do this for a real secret. Anyone who can read the file could guess a short one.
- To run everything on all files, use `pre-commit run --all-files`.

The hooks need pre-commit 4.4 or later on the `PATH`.

## Renovate

[Renovate](https://docs.renovatebot.com/) opens pull requests that update dependencies, on the first day of each month. Security fixes do not wait for that day. Its [GitHub app](https://github.com/apps/renovate) must have access to the repository. Add this to the repository as `.github/renovate.json`:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["github>fearfactor3/github-configurations//.github/renovate-shared"]
}
```

On top of Renovate's recommended settings, the shared ones:

- Update every commit of this repository in one pull request, so that the hooks and the workflows stay on the same one.
- Update hooks that are pinned to a commit with a `# frozen: <version>` comment.
- Update a download and its SHA-256 hash together. Put `# renovate: release=<owner>/<repo>` on the line above `VERSION`, and `SHA256` on the line below. `VERSION` must be the exact name of the release, such as `v1.2.3`.
- Update Helm chart versions in Terraform variables. Put `# renovate: chart=<name> repository=<url>` on the line above `default`.
- Wait until a release is 3 days old, except for security fixes, and merge nothing automatically.
- Open pull requests even when the Renovate app is set to silent mode, where it only scans. Other repositories stay silent.

Security fixes for Python and Go packages work without any setup. For GitHub Actions, also turn on Dependabot alerts in the settings of the repository. Renovate does not know which hooks, container images or downloads have security fixes, so those wait for the monthly update.

To get an update sooner, tick its box in the "Dependency Dashboard" issue that Renovate keeps in the repository. Renovate closes the issue when it has no updates to list, and reopens it when it does. If you close it while updates are listed, the next run reopens it. Warnings alone do not keep it open.

A change to these settings applies to every repository at once, because they are not pinned to a commit.

## Pull request template

Copy `.github/pull_request_template.md` to the same path in a repository. GitHub does not share it from here on its own.

## Versions

Replace `<commit>` with the full ID of the commit to use. To get the latest:

```sh
gh api repos/fearfactor3/github-configurations/commits/main --jq .sha
```

Keep the comment `# main` after it, because [Renovate](#renovate) looks for it. A change here reaches a repository only when that repository updates the commit in its own files.

This repository is public, so keep secrets and internal names out of it.
