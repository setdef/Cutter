# Publish your wheels to PyPI

In this guide, you set PyPI and your repository up so that Cutter publishes your wheels to PyPI with every release. You fill in or confirm one form on PyPI for each project. After that, nobody publishes, approves, or stores a token for any version. It works for a Python package, and for an app that has a wheel for each platform, such as the ones [Fledge](https://github.com/setdef/Fledge) builds.

You need:

- a project that Cutter releases, as in [Getting started](../getting-started.md);
- an account on PyPI with a verified email address and two-factor authentication, which owns the project if PyPI has it already;
- `cutter`, on your computer: [Get the command line](get-cutter.md).

## Upload the wheels from your build

Cutter publishes the `.whl` files that your CI run built, as `uv build --wheel` or `fledge build` writes them. Build them with the version that the version workflow outputs, as [Write the version into your project](publish-ci-artifacts.md#write-the-version-into-your-project) shows, and upload them in an artifact:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: uv build --wheel
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: wheels
          path: dist/*.whl
          if-no-files-found: error
```
<!-- SPDX-SnippetEnd -->

When a job for each platform builds one wheel, merge their artifacts into `wheels`, as [Build for several platforms](publish-ci-artifacts.md#build-for-several-platforms) shows for `release`.

> [!NOTE]
> PyPI refuses a wheel whose platform is plain `linux_x86_64`, which doesn't say which Linux it needs. Build it for `manylinux` or `musllinux`, as Fledge does, or with [auditwheel](https://github.com/pypa/auditwheel) or [cibuildwheel](https://cibuildwheel.pypa.io).

## Add the job

Add a job to the CI workflow that calls Cutter's release workflow, and pin the action at the same release of Cutter as your `release` job:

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
      - uses: setdef/Cutter/pypi@v2.10.2
        with:
          releases: ${{ needs.release.outputs.releases }}
          artifact: wheels
```
<!-- SPDX-SnippetEnd -->

This is a job of your own, with one step of Cutter's, where Cutter's other channels are workflows that you call. PyPI takes an upload only from a workflow file in your repository. Don't add another step to the job, since every step in it can get a token that publishes your project.

Keep the `continue-on-error` line. GitHub downloads the action before Cutter's code starts, and when that fails, the line keeps the run of a released commit from turning red. A red run would send the [build cop](../reference/build-cop.md) after that commit.

Put the job that uploads `wheels` in the `release` job's `needs:`, so that no release goes out without its wheels.

## Connect the project to PyPI

PyPI lets a workflow publish without a token once the project has a [trusted publisher](https://docs.pypi.org/trusted-publishers/): a repository and a workflow file that PyPI takes uploads from. PyPI adds one only on its website, so only you can take this step. `cutter` finds the values and shows you where they go. In your clone:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect pypi --dry-run
cutter connect pypi
```
<!-- SPDX-SnippetEnd -->

It takes the project's name from your `pyproject.toml`, or, without one, from the `.whl` files in `dist/`. You can also give it the name: `cutter connect pypi invoice`.

For a project that isn't on PyPI yet, it gives you the page and each value:

```text
invoice:
Open https://pypi.org/manage/account/publishing/
Under GitHub, give these values, and click Add:
  Project Name     invoice
  Owner            acme
  Repository name  invoice
  Workflow name    ci.yml
Press Enter once PyPI lists ci.yml for invoice, or type no:
```

1. Open the page, and log in to PyPI.
2. Under **GitHub**, paste the values, and choose **Add**. When PyPI refuses the name, as for one that is too close to another project's, choose another one for your project.
3. Go back to the terminal, and press Enter.

For a project that PyPI has, the link opens a form with the values filled in, and you only choose **Add**.

`cutter` never sees your password or a token. It can't see whether PyPI has the publisher either, since PyPI tells nobody, so it takes your word, and your next release shows whether it's right.

> [!WARNING]
> **PyPI doesn't keep a new name for you.** The project is there, and yours, only once your first release is on PyPI. Until then, anyone can take the name.

### Several new projects in one repository

PyPI takes one new project at a time for a workflow. `cutter` sets up the first one, and says which ones wait. Release the first, and then run `cutter connect pypi` again for the next. An account can have at most three such publishers waiting for their first release, over all its repositories.

## Release a version

Release as you always do. The `pypi` job uploads the wheels, and its summary has a line for each, such as `Published invoice-0.4.0-py3-none-any.whl to PyPI.` A person then installs the version with `pip install invoice`, or an app with `uv tool install invoice`. On a platform without a wheel, both stop, and say that they found none for it.

**When your newest release came before the setup,** open its CI run on GitHub, and run the `pypi` job there again. GitHub lets you do that for 30 days after the run.

## When something is missing

When Cutter can't publish a release, it files one issue in your repository, titled ``Cutter can't publish `v0.4.0` to PyPI``, which has the reason and what to do. [What a run says](../reference/pypi.md#what-a-run-says) lists every reason. Put it right, and run the `pypi` job of that run again: it uploads only what PyPI lacks.

Do that within 14 days of the release. PyPI takes no more files for a version after that.

Run `cutter connect pypi` again whenever you add a project, or rename the file of your CI workflow or your repository.

## See what Cutter would publish

To see which wheels a build would put on PyPI before you release it, let yourself ask for it when you start the workflow by hand:

1. Give your CI workflow an input that a person sets, under its `on:`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
     workflow_dispatch:
       inputs:
         preview:
           description: Say what Cutter would publish
           type: boolean
           default: false
   ```
   <!-- SPDX-SnippetEnd -->

2. In the `pypi` job, start it for that input too: `if: needs.release.outputs.published == 'true' || inputs.preview`.
3. When the job is in a GitHub environment, as [Let only some runs publish](#let-only-some-runs-publish) sets up, open your repository's **Settings**, **Environments**, `pypi`, and allow the branch that you want to try, such as `try-my-wheels`. GitHub fails the job on a branch that the environment's rules leave out.
4. Push your work to that branch, and start the workflow there: `gh workflow run ci.yml --ref try-my-wheels -f preview=true`.

The job's summary then has a line for each wheel, such as `Cutter would publish invoice-0.4.0-py3-none-any.whl to PyPI.` Cutter releases nothing from such a branch. On trunk, a run that passes releases what your changelog calls for, and the job publishes that. If you allowed the branch in an environment, take it out of the rules afterward: while it is there, a workflow on it can publish your wheels.

## Let only some runs publish

PyPI compares your repository and the file name of your CI workflow, and not the branch. So any job of that workflow that has `id-token: write` can publish, in a run for any branch or tag, and whoever can push a branch can change the workflow there. To limit that to the runs you choose, keep the job in a GitHub environment:

1. In your repository's **Settings**, open **Environments**, and create one named `pypi`. Under **Deployment branches and tags**, allow trunk, your `release/*` branches, and your `v*` tags. Don't add a required reviewer or a wait timer, since each run of the job would wait for it.
2. Give the job the environment, beside its `permissions:`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
       environment:
         name: pypi
         deployment: false
   ```
   <!-- SPDX-SnippetEnd -->

3. Run `cutter connect pypi`. It reads the environment from the job, and gives it with the other values.
4. When you had connected the project before, open the same page of the project, and remove the publisher that has no environment. While it is there, PyPI takes uploads from a job without the environment too.

## What this guide doesn't cover

- **Publishing a source distribution.** Cutter uploads wheels alone.
- **Publishing to TestPyPI, or another index.**
- **The artifact of a repository whose packages release apart.** One job publishes each package's release, from the folder of the artifact that is named by its tag prefix: [`artifact`](../reference/pypi.md#artifact).
- **Why it works this way:** [Packages go out after the release](../explanation/releases.md#packages-go-out-after-the-release).
