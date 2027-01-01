# The PyPI job

`setdef/Cutter/pypi` is an action, the one step of a job after `release`. It uploads the wheels that the run built to PyPI. [Publish wheels to PyPI](../how-to/publish-to-pypi.md) shows how to set it up.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  pypi:
    needs: release
    if: needs.release.outputs.published == 'true'
    runs-on: ubuntu-24.04
    continue-on-error: true
    environment:
      name: pypi
      deployment: false
    permissions:
      id-token: write
      issues: write
    steps:
      - uses: setdef/Cutter/pypi@v3.2.7
        with:
          releases: ${{ needs.release.outputs.releases }}
          artifact: wheels
```
<!-- SPDX-SnippetEnd -->

PyPI trusts the job itself, by [trusted publishing](https://docs.pypi.org/trusted-publishers/), so there is no token to store. It takes an upload only from a workflow file of yours, which is why this is a step of your own job and not a workflow that you call.

- **`runs-on`** has to be a Linux runner on x86-64.
- **`continue-on-error`** keeps the run green when GitHub can't download the action, so that the [build cop](build-cop.md) leaves your released commit alone.

> [!WARNING]
> **Don't add a step to the job.** Every step in it can publish your project.

## What a run does

For each release that the run published:

1. It takes the `.whl` files of the artifact, and checks each one's name and metadata.
2. It asks PyPI for a token that works for 15 minutes.
3. It uploads each wheel, the largest first, and skips one that PyPI has already. If PyPI refuses the largest, as for its size, Cutter uploads none, so that no version is there for some platforms alone.

A beta's wheel has the number as Python writes it, such as `2.0.0b1`. `pip install invoice` takes the highest version that isn't a beta, so a fix for an older version is nobody's default either.

## Inputs

| Input | What it is |
| - | - |
| `releases` | Required. The `releases` output of your `release` job. |
| `artifact` | Required. The artifact with your wheels. Other files in it are left out. For [several packages](settings.md#packages), put each one's in a folder named by its prefix. |

## Trusted publisher

[`cutter connect pypi`](cli.md#pypi) shows you the page, and these values:

| Field | Value |
| - | - |
| Owner, and repository name | Yours, such as `acme` and `invoice` |
| Workflow name | The file with the job, such as `release.yml` |
| Environment name | `pypi` |

## What a run says

When it can't publish a release, it files the issue ``Cutter can't publish `v0.4.0` to PyPI`` with one of these reasons. Put it right, and run the job again within 14 days, after which PyPI takes no more files for a version.

| Reason | What to do |
| - | - |
| PyPI answered `invalid-publisher`, or another code | Run `cutter connect pypi`, and compare the values. [PyPI's page](https://docs.pypi.org/trusted-publishers/troubleshooting/#token-minting) explains each code. |
| A wheel has another version number | The build didn't check out [Cutter's commit](prepare.md) |
| A wheel is for plain `linux_x86_64` | Build it for `manylinux` or `musllinux` |
| A wheel's name isn't one that Python allows, or `uv` can't read the file | Correct the build |
| PyPI has another file of the same name | Release the next version. PyPI takes each name only once. |
| PyPI refused the largest wheel | The message has PyPI's words. The limit is 100 MB, unless PyPI raised it for you. |
| The artifact has no wheel, or two different ones of one name | Correct the build |
| The artifact could not be downloaded, and Cutter publishes nothing of what arrived | Run the job again |
| A request failed | Run the job again |

## What it doesn't do

It doesn't upload a source distribution, attest a wheel, yank a version, or publish to another index.
