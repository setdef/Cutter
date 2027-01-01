# How to publish wheels to PyPI

This guide shows you how to have Cutter publish your wheels to PyPI with every release. You set it up once, and store no token. It works for a Python package, and for an app with a wheel for each platform, such as [Fledge](https://github.com/setdef/Fledge) builds.

You need:

- a project that Cutter releases: [Set up a project](cutter-init.md);
- an account on PyPI with two-factor authentication, which owns the project if it's there already;
- `cutter` ([Get the command line](get-cutter.md)) and [`gh`](https://cli.github.com), logged in as an admin of the repository.

## Build the wheels

In a job that builds [Cutter's commit](publish-files.md), build your wheels, and upload them:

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

Build a wheel for Linux as `manylinux` or `musllinux`, as Fledge and [cibuildwheel](https://cibuildwheel.pypa.io) do. PyPI refuses one that says only `linux_x86_64`.

## Add the job

Add the job that builds to the `needs:` of `release`. Then add this one:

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
      - uses: setdef/Cutter/pypi@v3.2.5
        with:
          releases: ${{ needs.release.outputs.releases }}
          artifact: wheels
```
<!-- SPDX-SnippetEnd -->

Leave the job as it is. Another step in it could publish your project too.

## Connect the project

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect pypi
```
<!-- SPDX-SnippetEnd -->

PyPI lets only a person, on its website, say which workflow to trust. The command shows you the page and what to enter:

```text
Open https://pypi.org/manage/account/publishing/
Under GitHub, give these values, and click Add:
  Project Name      invoice
  Owner             acme
  Repository name   invoice
  Workflow name     release.yml
  Environment name  pypi
Press Enter once PyPI lists release.yml for invoice, or type no:
```

For a project that PyPI has already, the link opens a form with the values filled in.

Commit the job, and push it to trunk. Your next release is on PyPI.

> [!WARNING]
> **A new name isn't yours until your first release is there.** Until then, anyone can take it.

## If it can't publish

Cutter files an issue that says why. Put it right, and run the `pypi` job of that run again, within 14 days. [What a run says](../reference/pypi.md#what-a-run-says) lists every reason.

Run `cutter connect pypi` again whenever you add a project, or rename your workflow's file or your repository.

## Related

- To try the job before a release: [See what Cutter would publish](preview-publishing.md).
