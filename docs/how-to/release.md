# How to release a version

This guide shows you how to release a change you've made, in a project that Cutter is set up for. To set one up, see [Set up a project](cutter-init.md).

## Land the change with its changelog entry

1. In the commit that makes the change, add an entry under `## [Unreleased]` in your changelog. Write it for the people who use your project, under the heading that fits:

   | Heading | For |
   | - | - |
   | `### Added` | Something people can do that they couldn't before |
   | `### Changed` | Something that works in another way |
   | `### Deprecated` | Something that will be removed |
   | `### Removed` | Something that is gone |
   | `### Fixed` | A bug that is fixed |
   | `### Security` | A vulnerability that is fixed |

2. If the change breaks something that people rely on, start the entry with `**Breaking:**`. Everything under `### Removed` counts as breaking without it.
3. Push to trunk.

> [!WARNING]
> **Mark every breaking entry.** Without the marker, Cutter gives the release a version number that says nothing broke, and people's tools install it.

Leave the version number in your files alone. Cutter writes it, and [works out which](../explanation/versions.md).

A change that your users wouldn't notice, such as a refactoring, can do without an entry. It goes out with the next change that has one.

## Check that it's out

Open the run in your repository's **Actions** tab. When its `release` job is green, the run's summary says:

```text
Published the release v0.4.0 of 9c8b7a6e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
```

The release is on your repository's **Releases** page, with the notes from your changelog and any files your run built. Trunk has a commit of Cutter's, with the version number and a dated heading. Pull before your next change.

## If nothing was released

The run's summary says why:

- **The changelog lists nothing new.** Add the entry, and push.
- **A job failed.** Cutter's [build cop](build-cop.md) takes Cutter's commit back, and then the commit that broke trunk. If yours broke it, fix it and push it again.
- **GitHub failed.** The `release` job is red, and the run says that the build cop runs this job again. Your change isn't at fault, so wait. The build cop tries for a day, and then files an issue.
- **GitHub skipped a job.** Cutter's commit is taken back, and Cutter files an issue that says which job it was. Have the job run and skip its steps instead, and push: [Skip the steps, not the job](leave-out-work.md#skip-the-steps-not-the-job).
- **You canceled the run.** Cutter's commit is taken back, and your next push releases the change.
- **Trunk was red already.** Cutter releases your change once trunk is green.
- **Another version was on its way.** Yours comes right after it.
- **The tag `v1.0.0` is there, and 1.0.0 isn't out.** Yours comes right after it, or once somebody takes 1.0.0 back: [If 1.0.0 doesn't come out](release-1.0.md#if-100-doesnt-come-out).
- **Cutter needs you.** It filed an issue in your repository that says what to do.

## Related

- To keep something from going out: [Stop a release](stop-a-release.md).
- To release the first stable version: [Release 1.0.0](release-1.0.md).
- To fix a version that people already have: [Release a fix for an older version](patch-release.md).
