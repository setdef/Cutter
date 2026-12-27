# The PyPI action

`setdef/Cutter/pypi` is an action. A job of your CI workflow that runs after the `release` job has it as its one step. For each release that the run published, whatever its version, it uploads the wheels that the run built to PyPI, with [trusted publishing](https://docs.pypi.org/trusted-publishers/): PyPI gives the job a token for its GitHub Actions token, and you don't store a PyPI token anywhere. [Publish your wheels to PyPI](../how-to/publish-to-pypi.md) has the steps to set it up.

It is an action, and not a reusable workflow as the others are, since [PyPI doesn't take an upload from a reusable workflow](https://docs.pypi.org/trusted-publishers/troubleshooting/#reusable-workflows-on-github) of another repository.

## Using it

Use it in a job that needs your `release` job, and that runs only when that job published a release:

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
    continue-on-error: ${{ github.ref_type == 'branch' }}
    permissions:
      id-token: write
      issues: write
    steps:
      - uses: setdef/Cutter/pypi@v2.12.2
        with:
          releases: ${{ needs.release.outputs.releases }}
          artifact: wheels
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says, the same one as in the `release` job. GitHub downloads the whole of Cutter at that tag, so the one pin covers the action and the code it runs.

| Key of the job | Why |
| - | - |
| `runs-on: ubuntu-24.04` | The action needs a Linux runner on x86-64. |
| `continue-on-error` | GitHub downloads the action before its code starts. It tries three times, and then the job fails. In a run for a branch, the run stays green all the same, so the [build cop](build-cop.md) leaves the released commit alone. |
| `environment` | Optional. The name of an environment of your repository, with `deployment: false`, so that GitHub doesn't create a deployment. PyPI then takes the job's token for a publisher with that environment, and the environment's rules for branches and tags decide which runs may publish. With a required reviewer or a wait timer, each run waits. |

The job starts after `release` has ended, so the `release` job's check of the run's other jobs doesn't count it. Keep the `if:` line: without it, the job takes a runner in every run of your CI workflow. To see what a build would publish before you release it, [add to the line](../how-to/publish-to-pypi.md#see-what-cutter-would-publish), so that the job also runs when you ask for it.

> [!WARNING]
> Don't add another step to the job. Every step in it can ask for the token that PyPI takes, and so can the actions and scripts it runs.

## Set up PyPI

PyPI gives a token only for a job that a trusted publisher matches. [`cutter connect pypi`](cli.md#pypi) shows you the page and the values for each project. A project that PyPI has takes them in its settings, under **Publishing**. For one that PyPI doesn't have, they go on [your account's page](https://pypi.org/manage/account/publishing/), with the project's name, and the first upload creates the project.

| Field | Value |
| - | - |
| Owner | The owner of your repository, such as `acme`. |
| Repository name | Your repository's name, such as `invoice`. |
| Workflow name | The file with the `pypi` job, such as `ci.yml`. |
| Environment name | Empty, or the name of the job's `environment`. |

A publisher without an environment matches a job with one too. PyPI compares neither the branch nor the job.

## What a run does

For each release in the `releases` input, in its order:

1. It takes the release's wheels: the `.whl` files of the [artifact](#artifact).
2. It checks each wheel before it uploads any. The file's name has the release's version, as Python spells it, such as `2.0.0b1` for `v2.0.0-beta.1`. The name starts with the project's in lowercase, with `_` for `-` and `.`. The platform isn't a plain `linux_x86_64`. And `uv` can read the wheel's metadata.
3. It asks PyPI which files it has of the project. One that PyPI has from the same file counts as published. For one that PyPI has from another file, the run stops, since PyPI takes a file name only once.
4. It asks GitHub for the job's token for the audience `pypi`, and PyPI for a token in exchange. That token works for 15 minutes, for each project whose publisher matches the job. As soon as Cutter has either, it writes the workflow command `::add-mask::` with it to standard output, so that GitHub's runner hides it in the job's log.
5. It uploads each wheel with `uv publish`, the largest first. When PyPI refuses the largest, the run uploads none of the project's others. When a later one fails, it goes on with the rest.

PyPI takes a file of up to 100 MB, and up to 200 MB for a project of an organization, unless [it raised the limit for you](https://docs.pypi.org/project-management/storage-limits/). Only PyPI knows the limit of a project, so the largest wheel goes first: when it is too large, no version is there for the other platforms alone.

A release with a wheel that isn't on PyPI at the end gets a warning for each problem, and one issue titled ``Cutter can't publish `v0.4.0` to PyPI``, and the job succeeds. Put right what the issue says, then run the `pypi` job of that run again: it uploads what PyPI lacks, and closes the issue once PyPI has every wheel of the release. GitHub lets you run a job again for 30 days after the run, as long as the run still has its artifact, and PyPI takes no more files for a version 14 days after its first. No later run publishes that release by itself.

**uv uploads.** The job downloads uv 0.13.8 from its GitHub release, and checks the archive's SHA-256 before it runs anything of it. uv gets the token from an environment variable that no other program does, and doesn't read your project's settings.

**A pre-release, or a patch of an older line, is nobody's default.** `pip install invoice` takes the highest version that isn't a pre-release, so 1.0.1 doesn't take the place of 1.1.0. Only when a project has nothing but pre-releases does it take one.

## Inputs

| Input | Default | What it is |
| - | - | - |
| `releases` | required | The [`releases`](release.md#outputs) output of your `release` job, passed as `needs.release.outputs.releases`. With `{}`, the run publishes nothing, and says what it would publish. |
| `artifact` | required | The name of the artifact that the run uploaded with its wheels: [`artifact`](#artifact). |

### `artifact`

The run takes each file whose name ends in `.whl`, and leaves out the others, such as an app's archive or a source distribution. So it may be the artifact that you give the `release` job, whose every file is attached to the GitHub release, or another one.

In a repository of several [packages](release.md#packages) that release apart, put each one's wheels in a folder of the artifact named by its tag prefix, such as `invoice/`. A release with no wheel there gets a notice, since not every project of a repository has to be on PyPI. A run for one package's tag may upload its wheels with no folder.

## Permissions

Grant the job these two, and no others:

| Permission | Why |
| - | - |
| `id-token: write` | To ask GitHub for the job's token, which PyPI takes in exchange for one that uploads. |
| `issues: write` | To file, update, and close the issue of a release that isn't on PyPI. |

## See what a run would publish

A run that didn't publish a release says in its summary what it would publish, and publishes nothing:

```text
Cutter would publish invoice-0.4.0-py3-none-manylinux_2_28_x86_64.whl to PyPI.
Cutter would publish invoice-0.4.0-py3-none-macosx_11_0_arm64.whl to PyPI.
PyPI doesn't have invoice yet. Before the release, run `cutter connect pypi`.
```

Such a run doesn't file an issue, and doesn't ask for a token. [See what Cutter would publish](../how-to/publish-to-pypi.md#see-what-cutter-would-publish) shows how to run the job only when you ask for it.

## What a run says

Each warning starts with `Cutter can't publish v0.4.0 to PyPI: `, and Cutter files the release's issue for it.

| Message | Kind | Cause |
| - | - | - |
| `PyPI has invoice-0.4.0-py3-none-any.whl already, so Cutter published nothing of it` | notice | An earlier run of the job uploaded the wheel. |
| `the artifact wheels holds no .whl file of invoice/v0.4.0, or this run didn't upload it, so Cutter published nothing of it to PyPI` | notice | In a repository of several packages, this one has nothing for PyPI. |
| `PyPI answered 422 to POST /_/oidc/mint-token: invalid-publisher` | warning | No publisher on PyPI matches the job. Run `cutter connect pypi`, and compare the values with what PyPI lists. The message has PyPI's status and its code for the problem, and nothing else of its answer. [PyPI's page](https://docs.pypi.org/trusted-publishers/troubleshooting/#token-minting) says what each code means. |
| `invoice-0.3.0-py3-none-any.whl is no wheel of 0.4.0` | warning | The build didn't check out the commit that the cut workflow gave, or ignored the version workflow's `version` output. |
| `invoice-0.4.0-py3-none-linux_x86_64.whl is for linux_x86_64, which PyPI takes no wheel for: build it for manylinux or musllinux` | warning | The wheel doesn't say which Linux it needs. |
| `PyPI takes Invoice-0.4.0-py3-none-any.whl only when its name starts with invoice` | warning | The tool that built the wheel doesn't write the name as Python's standard asks. |
| `invoice.whl has no name that a wheel can have` | warning | The file's name lacks the version or a tag. |
| `uv can't read invoice-0.4.0-py3-none-any.whl: No .dist-info directory found` | warning | The file isn't a whole wheel. The message ends with the last thing that uv says, up to 300 characters. |
| `PyPI has another file as invoice-0.4.0-py3-none-any.whl, and takes a file name only once` | warning | Someone uploaded the version from another build. Release the next version. |
| `the artifact wheels holds no .whl file of v0.4.0, or this run didn't upload it` | warning | The run has no such artifact, or it holds no wheel. |
| `the artifact wheels holds invoice-0.4.0-py3-none-any.whl more than once, with different files` | warning | Two jobs wrote the wheel, and not the same one. |
| `PyPI didn't take invoice-0.4.0-py3-none-win_amd64.whl: 400 File too large. Limit for project 'invoice' is 100 MB. ...` | warning | PyPI refused the upload. The message has the start of what PyPI says, up to 300 characters. |
| `Cutter held back invoice-0.4.0-py3-none-any.whl, so that nobody finds the version for some platforms alone` | warning | PyPI refused the project's largest wheel. |
| `PyPI answered 503 to GET /simple/invoice/` | warning | A request to PyPI failed. |
| `GitHub gave this job no ID token: grant id-token: write to the job that calls Cutter's workflow` | warning | The job lacks `id-token: write`. |
| `uv, which uploads the wheels, could not be downloaded` | warning | The download from GitHub failed, or its SHA-256 differs. |
| `the releases input is no object of releases with tags, as the release workflow's releases output is` | warning | The `releases` input isn't the release workflow's output. Cutter files an issue titled `Cutter can't tell which releases to publish to PyPI`. |
| `Cutter's Ruby could not be downloaded, so nothing went to PyPI; run this job of this run again` | warning | A download at the start of the job failed. Cutter can't file an issue without it, so only the run's page says so. |

In a run for a branch, neither a failed download nor an issue that GitHub refuses to file fails the run. When GitHub can't download the action itself, the job is red in a green run, and nothing else says so. In a run for a tag, such as `v1.0.0`, each of them fails the run, as for the release workflow: [Issues for a person](release.md#issues-for-a-person).

## What it doesn't do

- **Upload a source distribution,** or any file but a wheel.
- **Attest a wheel.** It uploads the wheel without a Sigstore attestation.
- **Look for a mismatch inside a wheel.** When a wheel's metadata has another name or version than the file's name, only PyPI finds it, after it may have taken another platform's.
- **Check how much room a project has left.** PyPI takes 10 GB for all files of a project, and 20 GB in an organization.
- **Yank or delete a version.**
- **Publish to TestPyPI, or another index.**
- **Publish a release on a later run.** Only the run that published a release, or that run's `pypi` job run again, publishes it.

## Cost

A run downloads Cutter, its Ruby, uv, and the artifact. It makes one request to PyPI for each project, one exchange for each release, and one upload for each wheel.
