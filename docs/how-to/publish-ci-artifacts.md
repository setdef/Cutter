# Publish what your CI builds

Cutter publishes the files that your CI run for a tag built and uploaded, and nothing else. In this guide, you set up your CI workflow to build your project with the tag's version on a tag run, and to upload the files a release publishes.

## Write the tag's version into your project

On a tag run, `github.ref_type` is `tag`, and `GITHUB_REF_NAME` holds the tag's name, such as `v0.4.0`. Before the step that builds, write the version, the tag's name without its `v`, into the file your build reads it from. For a gem whose version lives in `lib/invoice/version.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - if: github.ref_type == 'tag'
        run: sed -i "s/VERSION = \".*\"/VERSION = \"${GITHUB_REF_NAME#v}\"/" lib/invoice/version.rb
```
<!-- SPDX-SnippetEnd -->

For a Node.js package, `npm version` writes it into `package.json`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - if: github.ref_type == 'tag'
        run: npm version --no-git-tag-version "${GITHUB_REF_NAME#v}"
```
<!-- SPDX-SnippetEnd -->

Write it in the same job that builds and tests the files, so the files your tests checked carry the version. The change stays in the runner's checkout: nothing pushes it to a branch. After the release, Cutter's `record-command` raises the version on the branch the tag is on, which is trunk or, for a tag on a `release/X.Y` branch, that branch. Cutter runs no `record-command` on trunk for a tag on a release branch, so trunk's version file stays as it is: [The release workflow's `record-command`](../reference/release.md#record-command).

On a branch run, leave the version as it is. Those builds are tested and never published.

## Upload the files

Upload every file a release publishes, in one artifact, with [`actions/upload-artifact`](https://github.com/actions/upload-artifact), and give the `release` job that artifact's name:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"
```
<!-- SPDX-SnippetEnd -->

Cutter publishes each file under its file name and writes a `SHA256SUMS` file for them, so leave that file out of the artifact. Files from several jobs, such as one gem for each platform, go in one artifact: upload each job's files under a separate artifact name, and merge them in a job before `release` with [`actions/upload-artifact/merge`](https://github.com/actions/upload-artifact/tree/main/merge).

## Make the release job wait for every job

Put every job of the workflow in the `release` job's `needs:`. Cutter also checks that every other job of the run passed, so a job you leave out of `needs:` still stops the release when it fails, but `release` may then start before it ends and stop for that reason:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@9a37d0ea5749e1a918cc3fbe8d2ff927ce2b31e5 # v0.1.4
```
<!-- SPDX-SnippetEnd -->

## What this guide doesn't cover

- Publishing to a package registry, such as RubyGems.org or npm. Cutter publishes GitHub releases only. A job after `release` can publish the same files: read `needs.release.outputs.published` and `needs.release.outputs.tag` ([Outputs](../reference/release.md#outputs)).
