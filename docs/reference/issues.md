# Issues

When Cutter can't finish something, and no later run will, it files an issue in your repository. The run itself stays green, since a red run would blame a commit for it. Gems that wait for [RubyGems.org's limit on pushes](rubygems.md#rubygemsorgs-limit-on-pushes) get an issue too, though a later run pushes them.

Each issue says what happened, what Cutter tried, and what to do. A later run updates the open issue in place of filing another, and closes it once the problem is gone. Each has the label `cutter` and is by `github-actions[bot]`. Cutter finds its issues by both, and by a hidden first line, so leave those as they are.

| Title | What to do |
| - | - |
| ``Cutter can't release from `main` `` | It says which file, setting, command, or GitHub rule is in the way. Put it right, and push. |
| ``A job keeps Cutter from releasing from `main` `` | It says which job didn't pass, though none failed. If GitHub skipped the job, have it run and [skip its steps instead](../how-to/leave-out-work.md#skip-the-steps-not-the-job). If the job still ran, list it in the `needs:` of the `release` job. Then push. |
| ``Cutter can't finish the release of `v0.4.0` `` | GitHub failed for a day, or refused something. Put right what it says. If the tag is there, run the `release` job again. If it isn't, push. For the tag of 1.0.0, which you push, it says what is wrong with the tag's commit or which job didn't pass, and that nothing else is released meanwhile: [If 1.0.0 doesn't come out](../how-to/release-1.0.md#if-100-doesnt-come-out). |
| ``The build cop can't put `main` right`` | [What to do when trunk is red](../how-to/build-cop.md) |
| `The build cop can't run` | It says which setting or permission stops every run of the build cop |
| `The build cop can't follow its runs` | It says what GitHub refused. The build cop still works, and takes its next steps on its schedule. |
| ``Cutter can't start the per-push workflow on `main` `` | Give that workflow `workflow_dispatch`, or correct its name: [The per-push workflow](build-cop.md#the-per-push-workflow) |
| ``Fixes wait for `release/1.0` `` | It says whether the branch is red, which fixes Cutter skipped and why, or that GitHub refuses the push: [Release a fix for an older version](../how-to/patch-release.md) |
| `Cutter can't find your main branch` | Give its name as [`trunk`](settings.md#trunk) |
| ``Cutter can't move `stable` `` | GitHub refuses the push: [A GitHub App](github-app.md) |
| ``An entry is under ## [0.4.0] in `CHANGELOG.md`, and that release doesn't have it`` | Move the entry to `## [Unreleased]`, if it is a change that waits for a release: [An entry in the wrong place](../explanation/versions.md#an-entry-in-the-wrong-place). Then close the issue yourself. |
| ``Cutter can't publish `v0.4.0` to npm``, or another place | The page for that place lists every reason: [RubyGems.org](rubygems.md#what-a-run-says), [npm](npm.md#what-a-run-says), [PyPI](pypi.md#what-a-run-says), [Homebrew](homebrew.md#what-a-run-says), [Scoop](scoop.md#what-a-run-says), [WinGet](winget.md#what-a-run-says) |

Keep issues turned on in your repository. Without them, a job of your workflow only warns, and nobody hears of it who doesn't open the run. A run of the build cop fails instead.
