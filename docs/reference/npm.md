# The npm job

`setdef/Cutter/.github/workflows/npm.yml` is a reusable workflow, which a job after `release` calls. It publishes the npm packages that the run built. [Publish packages to npm](../how-to/publish-to-npm.md) shows how to set it up.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  npm:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/npm.yml@v3.3.0
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      artifact: npm-packages
      environment: npm
```
<!-- SPDX-SnippetEnd -->

npm trusts the job itself, by [trusted publishing](https://docs.npmjs.com/trusted-publishers), so there is no token to store.

## What a run does

For each release that the run published:

1. It takes the `.tgz` files of the artifact, and checks each `package.json`: the version number is the release's, `repository` is yours, and the package is public.
2. It asks npm for the right to publish every package, before it publishes any.
3. It publishes them with `npm publish`, and skips one that npm has already.

For a public repository, npm adds a [provenance statement](https://docs.npmjs.com/generating-provenance-statements) that says which commit and run a package came from. No script of the package runs.

### Packages that need each other

When a package requires another at exactly its own version number, as an app's main package requires the one for each platform, Cutter publishes the others first. npm can take minutes to show a package, so Cutter waits until it does, for 60 minutes at most, and then publishes the one that needs it. So nobody gets an app whose platform isn't there yet.

### Dist-tags

| The version | Its tag |
| - | - |
| The highest | `latest` |
| A beta | `beta` |
| A fix for an older version, such as 1.0.4 after 1.1.0 | `release-1.0` |

`npm install invoice` takes `latest`.

### Restricted packages

Cutter doesn't publish a package that only some accounts may install, since npm doesn't let the job see which versions of it exist. It stops when `publishConfig.access` is `restricted`.

> [!WARNING]
> **Say so in `package.json`.** If a package is restricted on npm alone, Cutter can't tell, and may give an older version the tag `latest`.

## Inputs

| Input | What it is |
| - | - |
| `releases` | Required. The `releases` output of your `release` job. |
| `artifact` | Required. The artifact with your `.tgz` files, which can be in any folder. For [several packages](settings.md#packages), put each one's in a folder named by its prefix. |
| `environment` | The environment that `cutter connect npm` made |

## Trusted publisher

[`cutter connect npm`](cli.md#npm) adds it. By hand, in the package's settings on npmjs.com:

| Field | Value |
| - | - |
| Organization or user, and repository | Yours, such as `acme` and `invoice`, in the letters' case that GitHub shows |
| Workflow filename | Your workflow's file, such as `release.yml`, and not Cutter's |
| Environment name | `npm` |
| Allowed actions | `npm publish` |

npm forgets a trusted publisher through which nothing is published for 2 days. After the first version, it stays.

## What a run says

When it can't publish a release, it files the issue ``Cutter can't publish `v0.4.0` to npm`` with one of these reasons, and the job stays green. Put it right, and run the job again: it publishes only what is missing.

| Reason | What to do |
| - | - |
| npm doesn't let the workflow publish a package | Run `cutter connect npm`. The package is new, or npm forgot the workflow after 2 days. |
| A package that another needs is in neither the artifact nor npm | Build it in the same run |
| A package has another version number | The build didn't check out [Cutter's commit](prepare.md) |
| `repository` isn't yours, or has other letters' case | Correct it in `package.json` |
| npm has the version from another file | Release the next version. npm takes each only once. |
| The artifact has no `.tgz` file, or two different ones for one package | Correct the build |
| A package was held back until another is there | Look at the reason for the other |
| npm took a package and hasn't shown it after 60 minutes | Run the job again once npm shows it |
| The artifact could not be downloaded, and Cutter publishes nothing of what arrived | Run the job again |
| npm refused the package, or a request failed | The message has npm's words |

## What it doesn't do

It doesn't attach packages to the GitHub release, deprecate or remove a version, or publish to another registry.
