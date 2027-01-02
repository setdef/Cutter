# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [3.5.1] - 2027-01-02

### Fixed

- The 10 minutes of the RubyGems.org key that `cutter connect rubygems` asks for begin once you have given your second factor, not before.

## [3.6.1] - 2027-01-02

### Fixed

- The 10 minutes of the RubyGems.org key that `cutter connect rubygems` asks for begin once you have given your second factor, not before.

## [3.6.0] - 2027-01-02

### Added

- `cutter connect npm` shows a package's size before it publishes the package.

### Fixed

- `cutter connect npm` publishes large packages over a slow connection. npm ended each upload that took longer than 60 seconds, even one that was still moving. It now gets 60 seconds and the time that the package takes at 20 kB a second. Other requests to npm keep their 60 seconds.

## [3.5.0] - 2027-01-01

### Changed

- `cutter connect rubygems` downloads every gem before it asks for your RubyGems.org login, so the 10 minutes of the key aren't spent on downloads.

### Fixed

- `cutter connect rubygems` says which gem it couldn't download through `gh`, and goes on with the others. It stopped with `an unexpected Cutter::Unpublishable`.

## [3.4.0] - 2027-01-01

### Added

- When RubyGems.org's limit on pushes holds gems of a release back, your build cop runs the release's `rubygems` job again, an hour or more after its last start, until the gems are there or the release is 2 days old. The build cop looks in the workflow that its `workflow` input names. The job still files an issue, and closes it once RubyGems.org has every gem.

## [3.3.4] - 2027-01-01

### Fixed

- GitHub no longer cancels the `rubygems` job after 10 minutes, which a release of many or large gems can take longer than. Cutter doesn't set a time limit on the job or its steps, so only GitHub's limit for a job, 6 hours, applies. RubyGems.org's key works for 15 minutes, and a job that still needs one then gets another.

## [3.3.3] - 2027-01-01

### Fixed

- A run of the release job leaves a `stable` that you moved or deleted where it is again, unless the run has a release of its own. 3.3.2 broke this: such a run for trunk moved the branch to your highest release. A move of `stable` that failed waits for your next version again, unless you run the job of that release again.
- When Microsoft's check of a version fails in a way that may pass, or Microsoft closes its request for want of activity, the build cop runs the `winget` job of the release again. For a release whose commit Cutter made, it found no run of the release, and filed an issue instead.

## [3.3.2] - 2027-01-01 [YANKED]

### Fixed

- A move of `stable` that failed no longer waits for your next version. The next run of the release job for trunk moves the branch to your highest release, and closes the issue about it: [`stable`](https://cutter.setdef.com/docs/reference/release_md.html#stable).

## [3.2.7] - 2027-01-01

### Fixed

- The jobs for npm and PyPI file an issue, with the failed download as the reason, when the download of your artifact fails before any file arrives. In a repository of several packages they stayed green with a notice alone, and the package didn't go out. An artifact whose name doesn't match itself as a pattern, such as `npm[x]`, is still read as one that the run didn't upload.
- When GitHub fails while Cutter releases the 1.0.0 that you tagged, the run says to run the release job again. It said that the build cop runs it again, and the build cop doesn't follow the run of a tag.

## [3.2.6] - 2027-01-01

### Fixed

- A release that goes on for more than an hour after Cutter first needs your GitHub App's token can still tag the packages that are left. In every job that uses the App, Cutter gets another token when the one it has is about to expire.
- A job that only says what it would publish says that it couldn't download your artifact, or that the run didn't upload it, when the download failed and no file arrived. It said that the artifact had nothing to publish.

## [3.3.1] - 2027-01-01

### Fixed

- When GitHub fails while Cutter releases the 1.0.0 that you tagged, the run says to run the release job again. It said that the build cop runs it again, and the build cop doesn't follow the run of a tag.
- The jobs for npm and PyPI file an issue, with the failed download as the reason, when the download of your artifact fails before any file arrives. In a repository of several packages they stayed green with a notice alone, and the package didn't go out. An artifact whose name doesn't match itself as a pattern, such as `npm[x]`, is still read as one that the run didn't upload.

## [3.3.0] - 2027-01-01

### Changed

- The `rubygems` job and `cutter connect rubygems` push nothing more once RubyGems.org says that its limit on pushes is reached, where the job pushed every file that was left, and warned as each was refused. The job warns once of how many files wait, and the issue of each release that waits says to run the job again later.
- The build cop no longer waits until a run is 6 hours old to run its `winget` job again, when a push started the run.

### Fixed

- A release that goes on for more than an hour after Cutter first needs your GitHub App's token can still tag the packages that are left. In every job that uses the App, Cutter gets another token when the one it has is about to expire.
- A job that only says what it would publish says that it couldn't download your artifact, or that the run didn't upload it, when the download failed and no file arrived. It said that the artifact had nothing to publish.

## [3.1.5] - 2027-01-01

### Fixed

- The `rubygems` job, run again, pushes only the files that RubyGems.org lacks. It pushed every file, and RubyGems.org counted each push toward its limits, so a release that had met a limit could be refused again.

## [3.2.5] - 2027-01-01

### Fixed

- Cutter no longer publishes the files that arrived from a download of your artifact that failed partway, some of which may be cut off. The release job fails before it makes a tag, and the build cop runs it again: [When a run is interrupted](https://cutter.setdef.com/docs/reference/release_md.html#when-a-run-is-interrupted). The jobs for npm and PyPI file an issue and stay green, and a job that only says what it would publish says that it couldn't download the artifact.

## [3.2.4] - 2027-01-01

### Fixed

- The `rubygems` job, run again, pushes only the files that RubyGems.org lacks. It pushed every file, and RubyGems.org counted each push toward its limits, so a release that had met a limit could be refused again.

## [3.1.4] - 2027-01-01

### Fixed

- `cutter connect rubygems` keeps back the gem with no platform in its name when a file of the release is named for another version that RubyGems.org has, and says which file. It left that file out, and pushed the gem with no platform.

## [3.2.3] - 2027-01-01

### Fixed

- `cutter connect rubygems` keeps back the gem with no platform in its name when a file of the release is named for another version that RubyGems.org has, and says which file. It left that file out, and pushed the gem with no platform.

## [3.1.3] - 2027-01-01

### Fixed

- GitHub no longer cancels the release job after 15 minutes, which a release of many packages takes longer than. Cutter doesn't set a time limit on the job or its steps, so only GitHub's limit for a job, 6 hours, applies.

## [3.2.2] - 2027-01-01

### Fixed

- GitHub no longer cancels the release job after 15 minutes, which a release of many packages takes longer than. Cutter doesn't set a time limit on the job or its steps, so only GitHub's limit for a job, 6 hours, applies.

## [3.1.2] - 2027-01-01

### Fixed

- Each link in an entry of the changelog leads to its page in the docs of the entry's version, at cutter.setdef.com. A link led to that page in the docs of the version you were reading, and from 3.0.0 on, 55 of them led nowhere.

## [3.0.1] - 2027-01-01

### Fixed

- Each link in an entry of the changelog leads to its page in the docs of the entry's version, at cutter.setdef.com. A link led to that page in the docs of the version you were reading, and from 3.0.0 on, 55 of them led nowhere.

## [3.2.1] - 2027-01-01

### Fixed

- Each link in an entry of the changelog leads to its page in the docs of the entry's version, at cutter.setdef.com. A link led to that page in the docs of the version you were reading, and from 3.0.0 on, 55 of them led nowhere.

## [3.1.1] - 2026-12-29

### Fixed

- `cutter connect` reads GitHub with your `gh` login, or the token in `GH_TOKEN`. It read your repository and its releases without a login, and stopped with a 403 once your address had used up the 60 requests an hour that GitHub allows for that.

## [3.2.0] - 2026-12-29

### Changed

- The issue about a 1.0.0 that Cutter can't publish says that nothing else is released until it is settled, and links the steps for that: [If 1.0.0 doesn't come out](https://cutter.setdef.com/docs/v3.2/docs/how-to/release-1_0_md.html#if-100-doesnt-come-out).

### Fixed

- `cutter connect` reads GitHub with your `gh` login, or the token in `GH_TOKEN`. It read your repository and its releases without a login, and stopped with a 403 once your address had used up the 60 requests an hour that GitHub allows for that.

## [3.1.0] - 2026-12-28

### Changed

- The issue about a skipped job that kept a version from coming out says how to leave the job's work out and still release: put the `if:` on the job's steps. It links the guide, [Leave out work that a change doesn't need](https://cutter.setdef.com/docs/v3.1/docs/how-to/leave-out-work_md.html).

## [3.0.0] - 2026-12-28

### Changed

- **Breaking:** Cutter releases every project in one way. The first job of your workflow commits the next version number and its dated changelog heading to the branch, your tests run on that commit, and the last job tags it. To upgrade from version 2 ([Upgrade from version 2](https://cutter.setdef.com/docs/v3.0/docs/how-to/upgrade-from-2_md.html)):
  1. If `stable` is your default branch, make trunk the default until a release that you make with version 3 has moved `stable`. GitHub runs the build cop from the default branch, and version 2's, which `stable` still has, could revert your upgrade.
  2. Take out of `.config/cutter.yml` each setting that version 3 doesn't have. `cutter lint` says which.
  3. Delete the workflow that calls the build cop, and run `cutter init`. It writes that workflow again, and shows the jobs `prepare` and `release` for the workflow that runs your tests.
  4. Put those two in place of the jobs that call `version.yml`, `cut.yml`, `proven.yml`, and `release.yml`. Have each of your other jobs check out the commit that `prepare` gives, and run `cutter lint` again: [Set up a project](https://cutter.setdef.com/docs/v3.0/docs/how-to/cutter-init_md.html).
- **Breaking:** The commits that Cutter makes for a release have another title. If your hooks, checks, or changelog tools go by the title, change them. The commit that a release tags is `chore: release v0.4.0`, or `chore: release invoice/v0.4.0, receipt/v1.3.0` for several packages. It has both the version number and the dated heading, and takes the place of two:
  - `chore: write v0.4.0 into the version files`, which Cutter no longer makes;
  - `chore: record v0.4.0 in the changelog`, which Cutter now makes only to copy the section of an older version, such as 1.0.1, from its release branch to trunk.
- **Breaking:** The build cop reverts, and follows the runs that it started, with no setting. Its inputs `revert` and `watch` are gone.
- **Breaking:** The build cop guards your trunk and every release branch, those of packages included, and looks back three days. The inputs `branches` and `days`, and the settings file's `build-cop` key, are gone.
- **Breaking:** The build cop's input `ci-workflow` is now `workflow`, with the default `release.yml`. `per-push-workflow` is a key of its own in the settings file, and no input.
- **Breaking:** The `homebrew` and `scoop` workflows push with your GitHub App, given as `app-id`, `app-environment`, and `app-private-key`, in place of a deploy key: [A GitHub App](https://cutter.setdef.com/docs/v3.0/docs/reference/github-app_md.html). Install the App on your tap and your bucket. Then delete the two deploy keys there, and the secrets that hold them.
- **Breaking:** From 1.0.0 on, Cutter moves the branch `stable`, or the one you name, whatever is on it. If you use a branch of that name for something else, give Cutter another: [`stable`](https://cutter.setdef.com/docs/v3.0/docs/reference/settings_md.html#stable).
- **Breaking:** Versions below 1.0.0 don't take fixes unless you ask. The newest one took security fixes before.
- **Breaking:** With `breaking: pre-release`, Cutter releases the major version once you take the setting out. It waited for you to push the tag.
- **Breaking:** `cutter connect rubygems`, `npm`, `pypi`, and `winget` refuse a job without an environment, and limit the environment to your trunk, your release branches, and your version tags. A gem that you connected before without an environment keeps a trusted publisher that accepts any branch. Run the command again, and then delete the older publisher on the gem's page on RubyGems.org.
- **Breaking:** For a package that npm lacks, `cutter connect npm` publishes the files that your newest release's run built, where it published a placeholder. So release a version first.
- **Breaking:** The JSON that `cutter init` writes has the keys `written`, `kept`, `workflow`, and `jobs`.
- **Breaking:** `cutter lint` no longer says how many places each `paths` entry covers, and its JSON has no `entries`. `--places` lists each place.
- **Breaking:** The `release` job fails when GitHub does, and the build cop runs it again for up to a day. It succeeded with a warning, and left the release to your next push.
- Homebrew's check of your formula runs in a job without a key, since Homebrew runs a formula's code to read it.

### Added

- The workflow `prepare.yml`, the first job of your workflow. It makes the commit that a run releases, and gives its SHA as `commit`, for each of your other jobs to check out: [Prepare](https://cutter.setdef.com/docs/v3.0/docs/reference/prepare_md.html). Someone who checks out a tag now finds the release's changes under a dated heading, and what your `record-command` changed.
- `cutter init` writes the build cop's workflow too, and shows the two jobs with the names of yours. `--workflow FILE` says which workflow runs your tests.
- `cutter lint` checks your workflows: a job that doesn't check out Cutter's commit, a job that `release` doesn't wait for, and pins of Cutter that differ.
- `before-1.0: true`, under `backports`, has versions below 1.0.0 take fixes: [Backports](https://cutter.setdef.com/docs/v3.0/docs/reference/backports_md.html).
- When a passing branch shows that the version number itself broke your tests, the build cop files an issue, and doesn't blame any of your commits.
- When GitHub skips a job of a run that was to release, Cutter files an issue that says which: [When a version doesn't come out](https://cutter.setdef.com/docs/v3.0/docs/reference/release_md.html#when-a-version-doesnt-come-out).

### Removed

- The workflows `version.yml`, `cut.yml`, and `proven.yml`. `prepare.yml` does what they were for.
- The release workflow's inputs `title`, `changelog`, `record-command`, `packages`, and `release-without-tag`. Give `changelog`, `packages`, and `record-command` in the settings file. A release has your repository's name in its title.
- The release workflow's output `record`.
- The settings `title`, `release-without-tag`, `tag-tested-commits-only`, and `tags-without-v`. Every passing run releases what the changelog lists, and each tag has its `v`.
- Releases of tags that you push, but for 1.0.0.
- The option `--force` of `cutter init`. A file that is there stays as it is.

### Fixed

- The build cop judges a branch by its runs for pushes and `workflow_dispatch` alone. GitHub lists a pull request from a fork's `main` among the runs of your `main`, so a stranger's failing pull request could turn your trunk red for Cutter, and a passing one could hide that it was broken. A scheduled run could do the same.
- Cutter's jobs pass in a run of any other event, such as `schedule` or `merge_group`, and release nothing there. They failed.
- When two runs push to a branch at the same moment, Cutter tries again. It filed an issue that said to let Cutter push.
- When a fix conflicts on the branch of an older version, Cutter files an issue, as its documentation says. Only a line in the run said so.
- What you push while 1.0.0 waits for its tag comes out once 1.0.0 is out. It waited for your next push.

## [2.9.2] - 2026-12-27

### Fixed

- `cutter connect homebrew`, `scoop`, and `winget` no longer store a secret in an environment that takes protected branches alone while your trunk has no branch protection rule, since GitHub then may let every branch in. They say what to change.

## [2.11.3] - 2026-12-27

### Fixed

- When `gh auth status` fails, `cutter connect homebrew`, `scoop`, and `winget` show what `gh` wrote on standard error, with GitHub tokens, passwords in addresses, and `Authorization` headers hidden, and tell you to run `gh auth login` only when `gh` has no login. They said to log in whatever the cause, such as a wrapper script or a policy that forbids `gh`. Every other message with `gh`'s words hides the same secrets.

## [2.12.3] - 2026-12-27

### Fixed

- When `gh auth status` fails, `cutter connect homebrew`, `scoop`, and `winget` show what `gh` wrote on standard error, with GitHub tokens, passwords in addresses, and `Authorization` headers hidden, and tell you to run `gh auth login` only when `gh` has no login. They said to log in whatever the cause, such as a wrapper script or a policy that forbids `gh`. Every other message with `gh`'s words hides the same secrets.

## [2.11.2] - 2026-12-27

### Fixed

- On Windows, `cutter connect homebrew`, `scoop`, and `winget` count a `gh` that they end after 60 seconds as failed. They took it for one that succeeded, so they could say that a secret was stored or a repository made when GitHub didn't have it. On every system, the message now says that `cutter` ended `gh`, and to run the command again.
- When GitHub refuses a request for making too many in a short time, and says so in its message alone, Cutter takes that for a limit that passes, and a later run goes on. It said that no run could get past the refusal until you put the cause right, and filed an issue.

## [2.12.2] - 2026-12-27

### Fixed

- On Windows, `cutter connect homebrew`, `scoop`, and `winget` count a `gh` that they end after 60 seconds as failed. They took it for one that succeeded, so they could say that a secret was stored or a repository made when GitHub didn't have it. On every system, the message now says that `cutter` ended `gh`, and to run the command again.
- When GitHub refuses a request for making too many in a short time, and says so in its message alone, Cutter takes that for a limit that passes, and a later run goes on. It said that no run could get past the refusal until you put the cause right, and filed an issue.
- A run no longer makes a tag that it may be unable to publish because GitHub's hourly limit on requests is near. It leaves such a package to a later run, and its summary says which and why. Before, a run with many packages could leave a tag with no release, whose version was used up. When GitHub refuses a request for a short time once the tag is out, the run waits and repeats it: [Many packages in one run](https://cutter.setdef.com/docs/v2.12/docs/reference/release_md.html#many-packages-in-one-run).
- With `tag-tested-commits-only: true`, your CI tests each commit that gets a tag, also where a job calls the proven-commit workflow: `proven` is `false` there for Cutter's commits, so their runs skip nothing. Before, the run of a version commit could skip your tests and release it.
- `tag-tested-commits-only: true` on your default branch holds for every release branch, also one that you cut before you set the key.

## [2.12.1] - 2026-12-27

### Fixed

- In a repository of several packages with the cut workflow, a run that you run again after it released some of its packages gives the others a commit that states every released version. Before, it cut a second commit without those, so a package's tag could have a tree in which another package stated its version before.

## [2.11.1] - 2026-12-27

### Fixed

- The npm workflow gets a release to npm in one run when npm is slow to show a package. It published one platform's package, waited up to 5 minutes, and only then the next, so the main package stayed back until you ran the job again. It now publishes every platform's package first, then waits once, for up to 60 minutes, and the job may run for 360: [Waiting for npm](https://cutter.setdef.com/docs/v2.11/docs/reference/npm_md.html#waiting-for-npm).

## [2.12.0] - 2026-12-27

### Added

- `tag-tested-commits-only` in `.config/cutter.yml` says which commits Cutter may tag: [`tag-tested-commits-only`](https://cutter.setdef.com/docs/v2.12/docs/reference/release_md.html#tag-tested-commits-only).
  - With `true`, only a commit that a CI run has tested, in every project. Cutter writes each version in a commit on your branch, and the run of that commit releases it.
  - With `false`, when your `release` job has no `artifact` and a job calls the version workflow, also a commit that the `release` job makes on the tested one, with nothing but the version written. A release then takes one CI run. Set it only when no job of yours builds or publishes anything from the run's own files, since those state the version before.
  - Without the key, nothing changes: a run releases a commit that Cutter made in it only when a job calls the cut workflow.

### Fixed

- In a repository of several packages, a run that writes versions on your branch, as when your CI calls the version workflow, releases each package whose version files state its version, and writes the versions of the others. Before, one package whose files stated an older version kept the run from releasing any, so a busy repository could go without a release for weeks: [Several packages from one run](https://cutter.setdef.com/docs/v2.12/docs/reference/release_md.html#several-packages-from-one-run).
- What keeps Cutter from writing one package's version, such as a tag with no release or a version file that is gone, no longer keeps the other packages from their versions and releases.
- The npm workflow gets a release to npm in one run when npm is slow to show a package. It published one platform's package, waited up to 5 minutes, and only then the next, so the main package stayed back until you ran the job again. It now publishes every platform's package first, then waits once, for up to 60 minutes, and the job may run for 360: [Waiting for npm](https://cutter.setdef.com/docs/v2.12/docs/reference/npm_md.html#waiting-for-npm).
- When you push a tag, such as `v0.4.0`, on a commit whose run releases that version with the cut workflow, the run no longer publishes its files under your tag, whose tree states the version before. It leaves the release to the run for the tag: [Releasing a commit with no tag pushed](https://cutter.setdef.com/docs/v2.12/docs/reference/release_md.html#releasing-a-commit-with-no-tag-pushed).
- The cut workflow gives a commit on the build cop's `bisect/` branches in a project with `release-without-tag: false` too. Before, such a project's build was skipped there, and the build cop couldn't revert a commit that broke it.
- When a release failed after its tag was made, running all the jobs of the run again finishes it, also once a revert or `release-without-tag: false` has landed. The cut workflow gave nothing to build then.
- A `release` job that can't download the record of the run's cut releases nothing, and says to run it again. It took the run for one without a cut, and wrote the version in a commit on trunk.

## [2.10.3] - 2026-12-27

### Fixed

- `cutter connect homebrew`, `cutter connect scoop`, and their jobs no longer write a first formula or manifest of an archive whose name has the release's version before the platform, such as `invoice-kit-0.4.0-arm64-darwin.tar.gz`. When that leaves nothing to write, they say to name the archive without the version, or to write the first one by hand: [The first formula](https://cutter.setdef.com/docs/v2.10/docs/reference/homebrew_md.html#the-first-formula), [The first manifest](https://cutter.setdef.com/docs/v2.10/docs/reference/scoop_md.html#the-first-manifest).
- On a `bisect/` branch, the proven-commit workflow outputs `proven` as `false`, so your jobs do their work where the build cop tries a commit. You need no condition of your own for that: [When a commit proves nothing new](https://cutter.setdef.com/docs/v2.10/docs/reference/proven_md.html#when-a-commit-proves-nothing-new).
- `cutter connect` and `cutter init` read a workflow that has YAML anchors and aliases, as GitHub does. `.config/cutter.yml` still can't have them.
- A Scoop manifest follows your releases when its addresses end in a fragment, such as `invoice-1.2.0.zip#/dl.zip`, and keeps the fragment. Before, a manifest with only such addresses never moved, and one with another address too got the new version beside the old address and hash.
- Scoop, WinGet, and Homebrew follow a version that comes after a period in a file's name, such as `Invoice.Setup.0.3.0.x64.exe`, as GitHub writes a space.
- WinGet takes a setup program whose name joins the word to another, such as `InvoiceSetup-x64.exe`.
- `cutter connect homebrew` and `scoop` no longer delete each other's deploy key in a repository that is both a tap and a bucket. Each channel's key has a title of its own. If your project has such a repository, run both commands again.
- The issue for a release that can't go to WinGet no longer closes just because you published a newer release. It closes once Microsoft has merged the release, or once a request with a later version is open or merged. Reopen an issue that closed while WinGet still lacked your release, if no later version took its place.
- The plan of `cutter connect winget` says that a person has to agree to Microsoft's Contributor License Agreement as the account that proposes, and that `cutter` doesn't do it for you. Only the text at the end said so.

## [2.11.0] - 2026-12-27

### Added

- A CI run can release the commit it tested, version and all, with no second run in between. A job that calls the cut workflow, `cut.yml`, once your tests pass, gives your build a commit with the next version in your version files, and the `release` job tags that one. Your release no longer waits for the run of the version commit, or for what others push meanwhile, and a run with nothing to release builds nothing: [The cut workflow](https://cutter.setdef.com/docs/v2.11/docs/reference/cut_md.html), [Publish what your CI builds](https://cutter.setdef.com/docs/v2.11/docs/how-to/publish-ci-artifacts_md.html#build-the-commit-that-cutter-cuts). When trunk has gone on, the tag is on a commit beside it, so `git describe` there gives an earlier release, and `git fetch --tags` gets the tag. A CI workflow that calls the version workflow goes on as before.

### Changed

- `cutter init` shows the cut job for a project that calls none of Cutter's workflows, in place of the version job.

### Fixed

- The RubyGems.org workflow and `cutter connect rubygems` push a version's gem for the platform `ruby`, such as `invoice-1.2.0.gem`, only once RubyGems.org has each of the release's other gems of that name. Before, a platform whose gem was missing there could install the `ruby` one. While one is missing, the `ruby` gem stays back and the release's issue says so: [The gem for the platform `ruby`](https://cutter.setdef.com/docs/v2.11/docs/reference/rubygems_md.html#the-gem-for-the-platform-ruby).
- `cutter connect homebrew`, `cutter connect scoop`, and their jobs no longer write a first formula or manifest of an archive whose name has the release's version before the platform, such as `invoice-kit-0.4.0-arm64-darwin.tar.gz`. When that leaves nothing to write, they say to name the archive without the version, or to write the first one by hand: [The first formula](https://cutter.setdef.com/docs/v2.11/docs/reference/homebrew_md.html#the-first-formula), [The first manifest](https://cutter.setdef.com/docs/v2.11/docs/reference/scoop_md.html#the-first-manifest).
- On a `bisect/` branch, the proven-commit workflow outputs `proven` as `false`, so your jobs do their work where the build cop tries a commit. You need no condition of your own for that: [When a commit proves nothing new](https://cutter.setdef.com/docs/v2.11/docs/reference/proven_md.html#when-a-commit-proves-nothing-new).
- `cutter connect` and `cutter init` read a workflow that has YAML anchors and aliases, as GitHub does. `.config/cutter.yml` still can't have them.
- `cutter connect homebrew` and `scoop` no longer delete each other's deploy key in a repository that is both a tap and a bucket. Each channel's key has a title of its own. If your project has such a repository, run both commands again.
- The issue for a release that can't go to WinGet no longer closes just because you published a newer release. It closes once Microsoft has merged the release, or once a request with a later version is open or merged. Reopen an issue that closed while WinGet still lacked your release, if no later version took its place.
- A Scoop manifest follows your releases when its addresses end in a fragment, such as `invoice-1.2.0.zip#/dl.zip`, and keeps the fragment. Before, a manifest with only such addresses never moved, and one with another address too got the new version beside the old address and hash.
- Scoop, WinGet, and Homebrew follow a version that comes after a period in a file's name, such as `Invoice.Setup.0.3.0.x64.exe`, as GitHub writes a space.
- WinGet takes a setup program whose name joins the word to another, such as `InvoiceSetup-x64.exe`.
- The plan of `cutter connect winget` says that a person has to agree to Microsoft's Contributor License Agreement as the account that proposes, and that `cutter` doesn't do it for you. Only the text at the end said so.

## [2.10.2] - 2026-12-27

### Fixed

- `cutter connect homebrew`, `scoop`, and `winget` no longer store a secret in an environment that takes protected branches alone while your trunk has no branch protection rule, since GitHub then may let every branch in. They say what to change.
- A run for a release branch carries fixes onto it when an `if:` of yours skipped a job of the run. It took the skipped job for a failure.
- When you run the `release` job again for a commit whose version Cutter wrote in a commit after it, and that version is out, the run finishes the release's record instead of saying that the tag exists already.

## [2.10.1] - 2026-12-27

### Fixed

- On a release branch, a change that a refused tag listed, and that its version can't have, no longer goes out in the next patch. A breaking change under `v1.0.1` on `release/1.0` now holds the branch's releases until you revert it, as it calls for `2.0.0`: [A refused tag on a release branch](https://cutter.setdef.com/docs/v2.10/docs/how-to/patch-release_md.html#a-refused-tag-on-a-release-branch).

## [2.9.1] - 2026-12-27

### Fixed

- `cutter connect homebrew`, `scoop`, and `winget` no longer keep a secret in an environment that every branch can use, as GitHub makes one when your job runs before the command. They limit it to runs of your trunk, release branches, and version tags first. If you ran one of these commands with an earlier `cutter`, run it again.

## [2.10.0] - 2026-12-27

### Added

- Fixes reach older versions below 1.0.0. With trunk at 0.12, Cutter carries each security fix that releases from trunk onto `release/0.11`, cuts that branch when it isn't there, and releases `v0.11.2` once the branch's CI passes. The rules under `backports` have other fixes, or older versions, take part too, and `security: []` turns it off. `end-of-life` takes such a branch. A version whose workflows pin Cutter v2.8.0 or earlier needs its pins changed first: [Fix a version below 1.0.0](https://cutter.setdef.com/docs/v2.10/docs/how-to/patch-release_md.html#fix-a-version-below-100).

### Changed

- The rules that you write under `backports` count your versions below 1.0.0 too. With trunk at 1.3 or at 2.0, `newest-majors: 2` covers your newest `0.X` version too, and `newest-minors` and `released-within-days` cover each one they reach. The default policy doesn't, but for a security fix until 1.1.0 is out. To keep such a version as it is, give it a past date under `end-of-life`: [The backport policy](https://cutter.setdef.com/docs/v2.10/docs/reference/release_md.html#the-backport-policy).

### Fixed

- `cutter connect homebrew`, `scoop`, and `winget` no longer keep a secret in an environment that every branch can use, as GitHub makes one when your job runs before the command. They limit it to runs of your trunk, release branches, and version tags first. If you ran one of these commands with an earlier `cutter`, run it again.

## [2.9.0] - 2026-12-27

### Added

- You can release a fix for an older version below 1.0.0. With trunk at 0.12, commit the fix on the branch `release/0.11`, and its passing run releases the next patch, such as `v0.11.2`, with no tag pushed. A run for such a branch releases patches of that version alone. The branch's workflows have to pin this release of Cutter or a later one: [What a run does](https://cutter.setdef.com/docs/v2.9/docs/reference/release_md.html#what-a-run-does).

### Changed

- On a release branch, only what is new since the newest tag picks the next version, whether or not that tag has a release on GitHub. So a branch whose version you took back, by deleting its release, still releases the next patch, even when that version had a breaking change: [The release before it](https://cutter.setdef.com/docs/v2.9/docs/explanation/versions_md.html#the-release-before-it).
- The WinGet workflow proposes a patch of an older version below 1.0.0 too, such as 0.11.2 after 0.12.0, in a request of its own, as it does from 1.0.0 on.

## [2.8.0] - 2026-12-27

### Added

- Cutter keeps a Scoop manifest in step with your releases, so `scoop update` gives people on Windows each version once it is out. A job that calls the Scoop workflow, `scoop.yml`, puts the version, addresses, and hashes in the manifest in your bucket, and leaves the rest as you wrote it. It writes your first manifest too. A manifest in which Scoop's check finds a new fault never takes the place of one that works, and you get an issue: [Publish your program through Scoop](https://cutter.setdef.com/docs/v2.8/docs/how-to/publish-to-scoop_md.html), [the Scoop workflow](https://cutter.setdef.com/docs/v2.8/docs/reference/scoop_md.html).
- `cutter connect scoop` makes what that job needs, after one yes: the bucket, a first manifest, and a deploy key that can write to the bucket alone, kept in an environment that only your trunk, release branches, and version tags can use. It acts through your `gh`: [`cutter connect`](https://cutter.setdef.com/docs/v2.8/docs/reference/cli_md.html#scoop). Read [who could misuse the key](https://cutter.setdef.com/docs/v2.8/docs/explanation/security_md.html#scoop).

## [2.6.1] - 2026-12-27

### Fixed

- The Homebrew workflow no longer publishes a formula when `brew audit` fails without saying why. It files an issue instead.

## [2.7.0] - 2026-12-27

### Added

- Cutter proposes your releases to WinGet, so that people on Windows can install each version with `winget install` once Microsoft has merged it. A job that calls the WinGet workflow, `winget.yml`, writes the files that WinGet needs from your release, has WinGet check them, and opens the pull request in Microsoft's repository, or puts a newer version into the open one. What you or a reviewer wrote there stays. Microsoft reviews each version, and may refuse your app: [Publish your app to WinGet](https://cutter.setdef.com/docs/v2.7/docs/how-to/publish-to-winget_md.html), [the WinGet workflow](https://cutter.setdef.com/docs/v2.7/docs/reference/winget_md.html).
- `cutter connect winget` sets a project up for that. The requests come from a second GitHub account, which you sign up for, and which can't write to your project. The command shows you the page that makes a token of it, refuses one that reaches more than a request needs, makes the fork, and keeps the token in an environment that only your trunk, release branches, and version tags can use: [`cutter connect`](https://cutter.setdef.com/docs/v2.7/docs/reference/cli_md.html#winget). Read [who could misuse the token](https://cutter.setdef.com/docs/v2.7/docs/explanation/security_md.html#winget).
- The build cop reads what Microsoft answers to those requests, for 30 days after a release, in a project that has `winget` in its settings and calls the build cop with `revert: true`. It has the job try again when a check failed for a reason that may pass, and files an issue for what only a person settles: [What Microsoft answers](https://cutter.setdef.com/docs/v2.7/docs/reference/winget_md.html#what-microsoft-answers).

### Changed

- A preview of what the Homebrew workflow would publish covers every package of a repository of several, each with the files under its tag prefix in your artifact.
- The issue that the Homebrew workflow files for a release it can't publish closes by itself once your tap's formulas are past that release.
- `cutter connect` stops at two jobs that call one channel with inputs that differ under `with:`, instead of following one of them.

### Fixed

- The Homebrew workflow no longer publishes a formula when `brew audit` fails without saying why. It files an issue instead.

## [2.5.1] - 2026-12-27

### Fixed

- When GitHub has no branch `main` and that is the name Cutter looked for, as after you rename the branch and before the settings file follows, the warning, the build cop's error, and the issue no longer propose `trunk: main`.

## [2.6.0] - 2026-12-27

### Added

- Cutter publishes your wheels to PyPI. A job with the PyPI action, `setdef/Cutter/pypi`, uploads the `.whl` files that your CI run built with each release, whatever its version, with no PyPI token stored. When it can't, it files an issue, and your run stays green: [Publish your wheels to PyPI](https://cutter.setdef.com/docs/v2.6/docs/how-to/publish-to-pypi_md.html), [the PyPI action](https://cutter.setdef.com/docs/v2.6/docs/reference/pypi_md.html).
- `cutter connect pypi` helps you set your projects up on PyPI. PyPI adds a trusted publisher only on its website, so the command shows you the page to open for each project, and each value to enter, and waits for you. It never sees a password or a token: [`cutter connect`](https://cutter.setdef.com/docs/v2.6/docs/reference/cli_md.html#pypi).
- Cutter keeps a Homebrew formula in step with your releases, so `brew upgrade` gives people each version once it is out. A job that calls the Homebrew workflow, `homebrew.yml`, puts the version, addresses, and hashes in the formula in your tap, and leaves the rest as you wrote it. It writes your first formula too. A formula in which Homebrew's check finds a new fault never takes the place of one that works, and you get an issue: [Publish your program through Homebrew](https://cutter.setdef.com/docs/v2.6/docs/how-to/publish-to-homebrew_md.html), [the Homebrew workflow](https://cutter.setdef.com/docs/v2.6/docs/reference/homebrew_md.html).
- `cutter connect homebrew` makes what that job needs, after one yes: the tap, a first formula, and a deploy key that can write to the tap alone, kept in an environment that only your trunk, release branches, and version tags can use. It acts through your `gh`: [`cutter connect`](https://cutter.setdef.com/docs/v2.6/docs/reference/cli_md.html#homebrew). Read [who could misuse the key](https://cutter.setdef.com/docs/v2.6/docs/explanation/security_md.html#homebrew).

### Changed

- The issue that the RubyGems.org workflow files for a release it can't publish gives the command that sets your gem up, `cutter connect rubygems`, for when RubyGems.org refused the key or the push because nobody had set up the workflow, as the npm and PyPI issues do.

### Fixed

- When GitHub has no branch `main` and that is the name Cutter looked for, as after you rename the branch and before the settings file follows, the warning, the build cop's error, and the issue no longer propose `trunk: main`.

## [2.5.0] - 2026-12-27

### Added

- Cutter publishes your packages to npm. A job that calls the npm workflow, `npm.yml`, publishes the `.tgz` files that your CI run built with each release, whatever its version, with no npm token stored and nobody approving anything. It publishes the packages of an app's platforms before the main one, and nothing when npm doesn't trust your workflow with each of them. A pre-release never becomes `latest`. It takes packages that anyone may install, not restricted ones. A release it can't publish gets one issue with what to do: [Publish your packages to npm](https://cutter.setdef.com/docs/v2.5/docs/how-to/publish-to-npm_md.html), [The npm workflow](https://cutter.setdef.com/docs/v2.5/docs/reference/npm_md.html).
- `cutter connect npm` sets your packages up on npm from your computer, however many there are. It has npm trust your CI workflow, and puts a placeholder on npm for each package that isn't there yet, which no package manager installs. When it had to log you in, it logs you out again at its end. Release within 2 days, or npm forgets the setup and you run it again: [`cutter connect`](https://cutter.setdef.com/docs/v2.5/docs/reference/cli_md.html#npm).
- The RubyGems.org workflow can say what it would publish without publishing it. Give its `artifact` input the name of the artifact with your gems. In a run that released nothing, the summary then has a line for each gem, and says which RubyGems.org has already: [See what Cutter would publish](https://cutter.setdef.com/docs/v2.5/docs/how-to/push-gems_md.html#see-what-cutter-would-publish).

### Changed

- The RubyGems.org workflow says "publish" where it said "push", as Cutter's other channels do. Its issues are titled ``Cutter can't publish `v1.2.0` to RubyGems.org``, and its summary says `Published invoice-1.2.0.gem to RubyGems.org.` If a script of yours looks for the old words, change it. A run still finds, updates, and closes the issues that an earlier Cutter filed.

### Fixed

- When Cutter can't read the `releases` input of the RubyGems.org workflow, the `rubygems` job files an issue and succeeds. Before, it failed, and the build cop could revert the released commit.

## [2.4.0] - 2026-12-27

### Added

- `cutter connect rubygems` sets your gem up on RubyGems.org from your computer, so that Cutter pushes every later release. It creates the gem from your newest GitHub release when RubyGems.org doesn't have it, and adds Cutter's workflow to the gem's trusted publishers. It shows its plan, asks once for your RubyGems.org password and second factor, a code or a security key, and keeps none of them. With `--dry-run`, it shows the plan alone: [Push your gem to RubyGems.org](https://cutter.setdef.com/docs/v2.4/docs/how-to/push-gems_md.html), [`cutter connect`](https://cutter.setdef.com/docs/v2.4/docs/reference/cli_md.html#cutter-connect).

## [2.3.0] - 2026-12-27

### Added

- Your mainline branch can have any name, and so can the branch that Cutter moves to each newest stable release. Give the names in `.config/cutter.yml`, as `trunk: main` and `stable: production`. Each key that you leave out keeps its own name, `trunk` or `stable`, as before. `cutter init` writes `trunk` when your clone shows which branch it is. When GitHub has no branch of the name you gave, Cutter releases and reverts nothing, and files an issue that says so. Since GitHub decides which jobs wait before Cutter can read the file, the release job of a run for a feature branch may now wait for a release that is going on. It isn't canceled for that, and it doesn't take a runner while it waits. It never waits in a pull request's run or on a `bisect/` branch: [The settings file](https://cutter.setdef.com/docs/v2.3/docs/reference/release_md.html#the-settings-file).

### Changed

- Cutter moves `stable` only when it is at a commit that one of your project's tags is on, where Cutter leaves it. Before, it moved the branch from any commit, by force, and overwrote whatever else you kept there. At any other commit, the release goes out, the branch stays, and Cutter files an issue: give another name as `stable`, or move the branch to your newest release's tag, or delete it: [Moving `stable`](https://cutter.setdef.com/docs/v2.3/docs/reference/release_md.html#moving-stable).

## [2.2.3] - 2026-12-27

### Fixed

- In a run for a branch, the `rubygems` job no longer fails when it can't download Cutter or its Ruby, or can't file an issue, so the build cop no longer reverts the released commit for either. It warns on the run's page, and you run the job again: [What a run says](https://cutter.setdef.com/docs/v2.2/docs/reference/rubygems_md.html#what-a-run-says).

## [2.2.2] - 2026-12-27

### Fixed

- When RubyGems.org's answer to the request for a key isn't JSON, or holds no key, the `rubygems` job files the release's issue and succeeds. Before, it failed, and the build cop could revert the released commit.

## [2.2.1] - 2026-12-27

### Fixed

- The RubyGems.org workflow pushes every version of your gem, `0.X.Y` and 1.0.0 included. Before, it pushed only the releases after 1.0.0. If you call it for a gem that RubyGems.org doesn't have, or that has no trusted publisher for the workflow, each release gets an issue until you set the gem up: [Push your gem to RubyGems.org](https://cutter.setdef.com/docs/v2.2/docs/how-to/push-gems_md.html).

## [2.1.3] - 2026-12-26

### Fixed

- When a run releases nothing, and so its build uploads nothing, its page no longer shows the error `Unable to download artifact(s): Artifact not found for name: release` from the release job. A run that would release its commit still warns that the artifact is missing, and a run for a tag still stops: [`artifact`](https://cutter.setdef.com/docs/v2.1/docs/reference/release_md.html#artifact).

## [2.2.0] - 2026-12-26

### Added

- You can stop a release that is on its way with one push, until the moment Cutter makes its tag. Revert the commit on the branch, and Cutter doesn't release a commit that contains it; or push `release-without-tag: false` in `.config/cutter.yml`, and no run for that branch makes a release until you take the line out. The held run succeeds, its summary says what held the release, and the other changes come out with the next commit whose run passes. A revert by the build cop counts too: [Stop a release](https://cutter.setdef.com/docs/v2.2/docs/how-to/stop-a-release_md.html).

### Changed

- The build cop takes fewer runners. It stops the run at the commit before once every failed job has ended there, and runs a job that failed there again alone. In a bisection, it stops a trial once every failed job has passed there: [Cost](https://cutter.setdef.com/docs/v2.2/docs/reference/build-cop_md.html#cost).

### Fixed

- When a run releases nothing, and so its build uploads nothing, its page no longer shows the error `Unable to download artifact(s): Artifact not found for name: release` from the release job. A run that would release its commit still warns that the artifact is missing, and a run for a tag still stops: [`artifact`](https://cutter.setdef.com/docs/v2.2/docs/reference/release_md.html#artifact).

## [2.1.2] - 2026-12-26

### Fixed

- While a failure from outside your repository lasts, the build cop goes on looking for its end when GitHub cancels the failed job because another job of its matrix failed first. Before, it left the branch to you once the run at the commit before had 3 attempts: [A failure from outside the repository](https://cutter.setdef.com/docs/v2.1/docs/reference/build-cop_md.html#a-failure-from-outside-the-repository).

## [2.1.1] - 2026-12-26

### Fixed

- A failure from outside your repository that fails one job at every commit, such as a security advisory, no longer keeps a commit that broke another job on the branch. When the build cop finds no commit to blame for the failed jobs together, it judges each alone, by the commits since that job last passed, also when no run has passed as a whole for days: [A job that didn't run in the last passing run](https://cutter.setdef.com/docs/v2.1/docs/reference/build-cop_md.html#a-job-that-didnt-run-in-the-last-passing-run).

## [2.1.0] - 2026-12-26

### Changed

- The build cop reverts a commit that adds a job which fails, renames a job which then fails, or gives a matrix another job which fails, since the job wasn't there before it. 2.0.0 reported such a commit and left it to you. It tries the commit before first, as for any other job: [A job that didn't run in the last passing run](https://cutter.setdef.com/docs/v2.1/docs/reference/build-cop_md.html#a-job-that-didnt-run-in-the-last-passing-run).

## [2.0.0] - 2026-12-26

### Changed

- **Breaking:** the `cutter` app for Linux on ARM64 needs glibc 2.39 or later, such as Debian 13, Ubuntu 24.04, or AlmaLinux 10. It no longer starts on Debian 12, Ubuntu 22.04, AlmaLinux 9, or anything older on ARM64, where the archives of 1.x need glibc 2.28. There, keep the archive of a 1.x release, such as [1.1.0](https://github.com/setdef/Cutter/releases/tag/v1.1.0), or run `exe/cutter` from a clone of Cutter with Ruby 4.1. Cutter's workflows don't use the app, so a project that calls them changes only its pins: [Get the command line](https://cutter.setdef.com/docs/v2.0/docs/how-to/get-cutter_md.html#pick-the-archive-for-your-computer).
- The `cutter` app runs on Ruby 4.1.0, in place of a preview of it.
- The build cop tells a commit that broke the branch from a failure that began outside your repository and lasts, such as a security advisory. Before it reverts, it tries the commit before again on a `bisect/` branch, and reverts only when a job that failed passes there and then fails at the commit again. It still reverts without that try where GitHub refuses the branch or the start of the workflow there, where none of the failed jobs runs on a `bisect/` branch, and for a commit whose CI run never started. The two need not run at the same time. When the job fails at both, or the commit before can't get as far as the job, the build cop reverts nothing, says so, and looks again by itself for 24 hours. A job that fails twice costs one more CI run, at the commit before, which the build cop stops once the failed jobs have passed there, and one more run of the failed jobs: [Trying the commit before](https://cutter.setdef.com/docs/v2.0/docs/reference/build-cop_md.html#trying-the-commit-before).
- When every commit of a batch passes on its `bisect/` branch, the build cop runs the failed jobs on your branch once more, and reports the run only if they fail again: [Bisecting a batch](https://cutter.setdef.com/docs/v2.0/docs/reference/build-cop_md.html#bisecting-a-batch).
- `cutter lint` checks your version files as they are on disk, so a project whose release would stop now fails here first. It fails for a file in `version-files` that isn't there or is a symbolic link, one with no line its entry describes, and one whose line states a version Cutter can't read, with the problem at its entry in the settings file and the texts Cutter looked for: [`cutter lint`](https://cutter.setdef.com/docs/v2.0/docs/reference/cli_md.html#cutter-lint).
- The release workflow needs no GitHub App once `stable` is your default branch, nor to release from a release branch whose workflow files differ from trunk's. Cutter asks GitHub for each tag, move of `stable`, version commit, and carried fix with the run's token, and uses the App's token, if you gave one, only where GitHub refuses. GitHub can still refuse the run's token a commit with a workflow file that no branch's tip has, as when Cutter cuts a release branch after trunk changed a workflow file: [A GitHub App](https://cutter.setdef.com/docs/v2.0/docs/reference/release_md.html#a-github-app) lists each such step and how to check a commit.
- When several jobs failed in a run, the message of the build cop's revert lists only those the reverted commit broke. Before, it listed every job that failed in the run: [What a run does](https://cutter.setdef.com/docs/v2.0/docs/reference/build-cop_md.html#what-a-run-does).
- The build cop asks GitHub for every revert and every `bisect/` branch with the run's token, so without a GitHub App it reverts a commit that changes a workflow file, and bisects a batch that holds one, where GitHub accepts that: where some branch's tip still has the older file, such as a release branch's. Where GitHub refuses, it uses your App's token, or without an App leaves the commit or the batch to you, as before. With `revert: false`, the `action` output for such a batch is `bisect` in place of `report`, and the summary says that GitHub may refuse the branch. For a run that tested one such commit it is `rerun`, since the build cop would try the commit before first: [GitHub App](https://cutter.setdef.com/docs/v2.0/docs/reference/build-cop_md.html#github-app).

### Fixed

- The build cop reverts a commit for a job only once that job has failed twice. Before, a job that first ran in a rerun, because a job it needs had failed in the attempt before, could get a commit reverted, or decide a bisection, by failing once: [What a run does](https://cutter.setdef.com/docs/v2.0/docs/reference/build-cop_md.html#what-a-run-does).
- The build cop never reverts a commit for a job that it hasn't seen pass without the commit. GitHub counts a run that skipped a job as passed, so before, the first commit after such a run could be reverted for a job that an earlier commit broke. The build cop now looks for the run in which the job last passed, and reverts the commit since then that broke it. When it finds none, as for a job that the commit adds, it reports the run and names the job: [A job that didn't run in the last passing run](https://cutter.setdef.com/docs/v2.0/docs/reference/build-cop_md.html#a-job-that-didnt-run-in-the-last-passing-run).

## [1.1.0] - 2026-12-26

### Added

- Where another gem in a `Gemfile.lock` requires yours at exactly its version, such as `invoice (= 0.4.0)`, Cutter writes the new version there too, in the lockfiles you list with `kind: Gemfile.lock` and in those it finds. So the gems of one repository that pin one another install together at each version commit, with no declaration for each pin: [Pins in a lockfile](https://cutter.setdef.com/docs/v1.1/docs/reference/release_md.html#pins-in-a-lockfile).
- An entry of `version-files` may have `paths`, a pattern such as `docs/**/*.md`, in place of `path`. It keeps in step every place in the matching files that states your last release between its `before` and `after`, so one entry covers each example in your documentation, and leaves a place you set to another version: [Places in many files](https://cutter.setdef.com/docs/v1.1/docs/reference/release_md.html#places-in-many-files).
- In a repository of several packages, `version-files` beside `packages` holds entries that apply to each package, with `{package}` in place of the package's name. So one entry keeps every pin between your packages in step in a file of your project's format, those of a package you add later included: [Entries every package shares](https://cutter.setdef.com/docs/v1.1/docs/reference/release_md.html#entries-every-package-shares).
- `cutter lint` says how many places each entry of `version-files` with `paths` covers, and `cutter lint --places` lists every place Cutter keeps your version in, with its file, line, and column. The JSON document has them under `entries` and `places`: [Places Cutter keeps in step](https://cutter.setdef.com/docs/v1.1/docs/reference/cli_md.html#places-cutter-keeps-in-step).
- `cutter lint` reports a file in `version-files` that isn't there, and one that has no line its entry describes. A run already released nothing for either.
- When you list no `version-files`, Cutter finds your gem's lines in each `Gemfile.lock` of the repository that locks the gem by its folder, such as the one at the root of a repository of several gems, and no longer only in the one at the gem's root: [Files Cutter finds](https://cutter.setdef.com/docs/v1.1/docs/reference/release_md.html#files-cutter-finds).
- The build cop can judge the first push after a release by its one commit. The release workflow starts your per-push workflow beside your CI workflow after each commit it pushes with the run's token: a record commit, a version commit, or fixes carried to a release line. It takes the workflow's file name from `per-push-workflow`, below `build-cop` in `.config/cutter.yml`, and can't read the build cop's input of that name, so move the name into the file: [The per-push workflow](https://cutter.setdef.com/docs/v1.1/docs/reference/release_md.html#the-per-push-workflow). Move the build cop's `branches` and `days` inputs with it, since the build cop ignores all three once the file has a `build-cop` key. If a job of yours starts the per-push workflow after a release, delete the job, so that no commit gets two runs.

### Fixed

- While one failure keeps a branch red, you hear of it once. The build cop leaves the branch's issue open while it runs failed jobs again or bisects, and closes it when the branch is green or holds a revert. Before, it closed the issue at each rerun and filed another when the rerun failed: [Issues for a person](https://cutter.setdef.com/docs/v1.1/docs/reference/build-cop_md.html#issues-for-a-person).
- When Cutter finds your version files, it leaves out one that is a symbolic link, such as a `version.rb` that points at another file. It doesn't write through a link, so before, each run that had a version to write filed an issue in place of releasing: [Files Cutter finds](https://cutter.setdef.com/docs/v1.1/docs/reference/release_md.html#files-cutter-finds).
- At a release's tag, the examples in the README and the pages under `docs/` pin that release. At v1.0.0's, they pin v0.10.26. The examples pin Cutter at its release's tag, such as `setdef/Cutter/.github/workflows/release.yml@v1.0.0`, which GitHub lets nobody move, since the release is immutable. Workflows that pin a commit's full SHA work as before. For v0.9.3 and earlier releases, whose tags can be moved, keep the full SHA: [Pinning Cutter](https://cutter.setdef.com/docs/v1.1/docs/reference/README_md.html#pinning-cutter).
- `cutter init` pins the jobs it shows at the tag of the release it came from, as the pages do, in place of the commit's SHA. In the settings file it writes, the address of the JSON Schema has the release's tag too, unless your workflows pin a commit: [What `cutter init` writes](https://cutter.setdef.com/docs/v1.1/docs/reference/cli_md.html#what-cutter-init-writes).

## [1.0.0] - 2026-12-26

### Changed

- From this release on, a breaking change raises the major version.

## [0.10.26] - 2026-12-26

### Changed

- Cutter reads a settings file of up to 512 KiB, up from 64 KiB, so a repository with hundreds of `version-files` declarations fits in one: [The settings file](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#the-settings-file). `cutter lint` of the same release accepts the same sizes.
- Cutter's jobs in your runs use the default Ruby of [outfit-rb/builds 1.0.0](https://github.com/outfit-rb/builds/releases/tag/v1.0.0), in place of 0.5.4's. It is Ruby 4.1.0, as before. A [`record-command`](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#record-command) can call `String#crypt`, which raised `NotImplementedError` in 0.5.4's.

### Fixed

- `cutter lint` no longer stops with `an unexpected Psych::SyntaxError` on a settings file that is over the size limit and isn't YAML. It reports the size.

## [0.10.25] - 2026-12-25

### Changed

- Cutter's jobs in your runs use Ruby 4.1.0, in place of 4.0.9: the default Ruby of [outfit-rb/builds](https://github.com/outfit-rb/builds/releases/tag/v0.5.4). Each job downloads it from that release, and doesn't unpack an archive whose SHA-256 isn't the one in the commit of Cutter you pin. A `record-command` finds this Ruby first on its `PATH`, so a command that runs `ruby`, `gem`, or `bundle` runs 4.1.0: [`record-command`](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#record-command).

## [0.10.24] - 2026-12-25

### Fixed

- The changelog of a release branch keeps the release the branch was cut at. Recording the first patch, such as `v1.0.1` on `release/1.0`, writes the dated section and the link of `v1.0.0` too, where before its entries left `## [Unreleased]` and no section listed them. In a branch whose first patch is recorded already, add the section by hand: [The record commit](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#the-record-commit).

## [0.10.23] - 2026-12-25

### Fixed

- A `version-files` entry of `kind: Gemfile.lock` no longer holds every release when the `Gemfile.lock` has no `CHECKSUMS` section, as an older Bundler writes one. Cutter writes the version into the gem's line under `PATH`: [Version files](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#version-files).
- `cutter lint` reports a tracked `Gemfile.lock` that locks a gem whose version file `version-files` lists, when no entry there writes it. Without the entry, Bundler refuses to install once Cutter raises the version: [`cutter lint`](https://cutter.setdef.com/docs/v0.10/docs/reference/cli_md.html#cutter-lint).
- The run for trunk of the commit you tag `v1.0.0` no longer warns that a later commit's run releases its changes when the run for the tag has already published 1.0.0. It names 1.0.0 as the commit's version, in the `version` outputs too, and says that the run for the tag releases it or that GitHub has published it: [Release 1.0.0](https://cutter.setdef.com/docs/v0.10/docs/how-to/release-1_0_md.html#release-100).
- A patch released from an older line, such as `v1.0.1` after `v1.1.1`, no longer becomes GitHub's latest release, so links to `releases/latest` keep downloading your highest version. When such a patch is marked as the latest already, edit your highest release on GitHub and select **Set as latest release**: [GitHub's latest release](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#githubs-latest-release).

## [0.10.22] - 2026-12-25

### Fixed

- A CI workflow that also runs for `pull_request` no longer turns pull requests red. The `version` and `release` jobs pass with a notice there, and do nothing: [Calling it](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#calling-it).

## [0.10.21] - 2026-12-23

### Fixed

- The build cop no longer reverts a commit for a job that was canceled, such as one that GitHub canceled because another job of its matrix failed. It judges a commit only by the jobs that failed. When such a job is canceled on a commit's `bisect/` branch, the build cop runs the failed jobs again, and reports the run when the job is canceled in all 3 attempts. A job that runs past its `timeout-minutes` counts as canceled too, so set the limit on the step that may hang: [What it needs from your CI](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#what-it-needs-from-your-ci).
- A connection that GitHub or the network drops, a TLS error, or an answer that is cut off or isn't HTTP now counts as a failed request, as a timeout does. A run for a branch warns and succeeds, a later run releases the changes, and no step ends with a Ruby backtrace for it: [When GitHub fails a run for a branch](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#when-github-fails-a-run-for-a-branch).

## [0.10.20] - 2026-12-23

### Fixed

- An entry that git puts under a dated section, when you rebase or merge its commit over the one in which Cutter dated a release, is no longer lost. The next release lists it when its commit changed more than documentation, and otherwise a run for the branch warns and files an issue that quotes it: [An entry added under a dated section](https://cutter.setdef.com/docs/v0.10/docs/explanation/versions_md.html#an-entry-added-under-a-dated-section).
- The build cop no longer reverts the last commit of a batch for a failure that no trial showed. It counts a commit as passing only when the jobs that failed on the branch ran on its `bisect/` branch, and it tries the last commit too when every commit before it passes. When GitHub skipped such a job there, or the last commit passes, it reverts nothing and reports the run: [Bisecting a batch](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#bisecting-a-batch).
- A failed request to GitHub, or a failed git command, no longer fails the release job in a run for a branch, so the build cop doesn't revert a commit for it. The job warns and succeeds, and a later run releases the changes. When GitHub refuses every run, or failed the run after it tagged the commit, the run files an issue: [When GitHub fails a run for a branch](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#when-github-fails-a-run-for-a-branch).

## [0.10.19] - 2026-12-23

### Fixed

- The build cop reverts a commit whose lines have a later commit's lines right beside them, such as a changelog entry with the next commit's entry below it. The revert takes out the lines the commit added and keeps every later line. Before, it reported the conflict and left the branch red for a person: [A revert beside later lines](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#a-revert-beside-later-lines).

## [0.10.18] - 2026-12-23

### Fixed

- The build cop starts your CI workflow, or your per-push workflow, on the tip of a branch that holds a revert when no run of it tests the tip. GitHub can create the run the build cop asks for after its revert at the commit before it, so before, the revert stayed untested until your next push: [What a run does](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#what-a-run-does).

## [0.10.17] - 2026-12-23

### Fixed

- While `v1.0.0` is tagged on your branch and GitHub has no published release of it, a run for the branch releases nothing, and doesn't write a version commit: its notice says which tag it waits for. Before, the run for a later commit released what 1.0.0 lists as `v1.1.0`, or as `v2.0.0`: [A `v1.0.0` tag with no release](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#a-v100-tag-with-no-release).

## [0.10.16] - 2026-12-23

### Changed

- The build cop runs a run whose failed jobs never got a runner again until the run is 24 hours old, or has had GitHub's limit of 50 reruns, and only then reports it. Before, it reported the run after two reruns: [What a run does](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#what-a-run-does).

## [0.10.15] - 2026-12-23

### Fixed

- The record commit leaves an entry that states a change made after the release's tagged commit under `## [Unreleased]`, so the next release lists it, also when the entry took the place of one the release listed: a new entry written where a revert took one out, or an entry changed with the code it describes, such as one for a pin that moved again. An entry that was only reworded since the tagged commit, by commits that change documentation alone, still goes with the release, and the run's summary and a warning name it. Before, Cutter took any entry in the place of a released one for that one reworded, so the change left `## [Unreleased]` and no release listed it: [An entry reworded after its release](https://cutter.setdef.com/docs/v0.10/docs/explanation/versions_md.html#an-entry-reworded-after-its-release).

## [0.10.14] - 2026-12-23

### Fixed

- The build cop's watch keeps following a run when GitHub answers with a status of 5xx or 429, or doesn't answer: it asks again a minute later, within its 50 minutes. Before, it stopped at the first such answer and left the run to the build cop's schedule: [Watching the runs it started](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#watching-the-runs-it-started).
- A run for trunk or a release branch whose version files state an older version, while the branch's tip states the one it previews, starts your CI workflow on the tip when the tip has no run. GitHub can create the run Cutter asks for after a version commit at the commit before it, so before, the release waited for your next push: [The version commit](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#the-version-commit).

## [0.10.13] - 2026-12-10

### Fixed

- A run for trunk or a release branch at a commit that holds a tag GitHub has published, such as a pre-release Cutter released there or `v1.0.0` you pushed, names that tag as the commit's release, in its summary, its outputs, and the version workflow's `version` output. It records that release where no run has, and otherwise says `GitHub has published v2.0.0-beta.1, and its record is finished.` Before, such a run held with a notice that the run for that tag releases it, and at a pre-release's commit it named the next pre-release: [Releasing a commit with no tag pushed](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#releasing-a-commit-with-no-tag-pushed).

## [0.10.12] - 2026-12-10

### Fixed

- A run for trunk or a release branch at a commit that holds another tag GitHub has no release of, such as `v1.0.0` you pushed, says that a later commit's run releases the commit's changes if the run for that tag stops. Before, it said only that the run for that tag releases the commit, which is false once that run has stopped: [Releasing a commit with no tag pushed](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#releasing-a-commit-with-no-tag-pushed).

## [0.10.11] - 2026-12-10

### Fixed

- A run for a branch whose version file states a version Cutter can't read, such as `1.02.0`, says which versions Cutter reads: three numbers, none with a leading zero, or a pre-release of the form it makes, in the file's spelling. Before, it said that the version isn't three numbers, which `1.02.0` is: [What a run says](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#what-a-run-says).

## [0.10.10] - 2026-12-10

### Fixed

- With `breaking: pre-release`, a pre-release's tag that you push no longer holds back the run for trunk at its commit, or at any commit before it, with a notice that the run for that tag releases it: Cutter doesn't release such a tag. The tag still uses its number up, so the run for trunk at its commit releases the next pre-release: [`breaking`](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#breaking).

## [0.10.9] - 2026-12-10

### Added

- `breaking: pre-release` in `.config/cutter.yml` releases pre-releases toward a new major version from 1.0.0 on. A passing run for trunk whose changelog calls for 2.0.0 releases `v2.0.0-beta.1`, then `v2.0.0-beta.2` for the next run with new entries. GitHub marks each as a prerelease, so it is never your latest release. Cutter records none of them, moves no `stable` for them, and carries their fixes onto your release lines. You release 2.0.0 by pushing its tag, and its notes list every entry since your last release without a prerelease part. Each pre-release's version is written into your version files as each kind's tool writes it, such as `2.0.0.pre.beta.1` for a gem, and the RubyGems workflow pushes its gems: [`breaking`](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#breaking).

## [0.10.8] - 2026-12-10

### Fixed

- The build cop treats a commit whose 3,000 files GitHub lists, with no workflow file among them, as one that may change a workflow file, since GitHub lists no more than 3,000 files of a commit and doesn't say when it left some out. It reverts such a commit, or bisects a batch that holds one, with your GitHub App's token where you gave one, and reports it where you gave none, as it does for a commit that changes a workflow file. Before, it tried the run's token for such a commit, which GitHub refuses when the commit does change one: [What it never reverts](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#what-it-never-reverts).

## [0.10.7] - 2026-12-10

### Added

- The proven-commit workflow has a third output, `kind`: `version` for a proven version commit, `record` for a proven record commit, and empty when `proven` is `false`. A job that takes the parent's files can build again on a version commit, whose parent's tree states the version before: [The proven-commit workflow](https://cutter.setdef.com/docs/v0.10/docs/reference/proven_md.html).

### Fixed

- An entry that gains the `**Breaking:**` marker, or moves under a heading whose change is higher, after a release's tagged commit is a new entry: the record commit leaves it under `## [Unreleased]`, and the next release takes the version it calls for. Cutter counted such an entry as the release's, reworded, and took it out with the release's entries, so the change it now describes got no version and left `## [Unreleased]`: [How Cutter picks a version](https://cutter.setdef.com/docs/v0.10/docs/explanation/versions_md.html#the-release-before-it).

## [0.10.6] - 2026-12-10

### Changed

- The proven-commit workflow counts a job of the parent's run that an `if:` skipped as passed, where it counted it as not passed. A version commit of a project with a job that runs only when the run published, such as one that pushes gems, now proves nothing new: [The proven-commit workflow](https://cutter.setdef.com/docs/v0.10/docs/reference/proven_md.html).

## [0.10.5] - 2026-12-10

### Added

- The proven-commit workflow, `proven.yml`, which a job early in your CI workflow calls: on a version commit or a record commit that Cutter wrote, which changes nothing the run of its parent proved, it sets `proven` to `true` and `run-id` to that run's ID, so that your jobs skip their work and take that run's files, and on every other commit `proven` is `false`. Cutter checks what the commit changes and that the parent's run passed every job, and answers `false` with a notice whenever it can't tell. Callers that don't call it see no change: [The proven-commit workflow](https://cutter.setdef.com/docs/v0.10/docs/reference/proven_md.html).
- The `tags-without-v` setting of `.config/cutter.yml`: with `true`, Cutter reads and makes your tags as the version alone, such as `0.4.0`, or a package's tag prefix and the version, such as `invoice/0.4.0`, in place of `v0.4.0`. It defaults to `false`, which keeps the tags you have, `cutter lint` and the schema check it, and `cutter init --force` keeps it: [`tags-without-v`](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#tags-without-v).

### Changed

- The macOS app of `cutter` needs macOS 26 or later, where it needed macOS 14.

## [0.10.4] - 2026-12-07

### Fixed

- A CI run with many jobs releases. Where GitHub answered 502 to Cutter's list of the run's jobs, so that the release job stopped with `GitHub answered 502 to GET /repos/OWNER/REPOSITORY/actions/runs/RUN/jobs?filter=latest&per_page=100` and running it again met the same answer, Cutter now asks for 30 jobs in a page, GitHub's default, and follows the pages. The build cop's list of an attempt's jobs asks the same way.

## [0.10.3] - 2026-12-07

### Added

- The RubyGems.org workflow, `rubygems.yml`, which a job after your `release` job calls with the `releases` output: for each release after your gem's 1.0.0 that the run published, it pushes each `.gem` file of the GitHub release to RubyGems.org with trusted publishing, so you store no RubyGems.org key. A release it can't push gets an issue, and the job succeeds. Callers that don't call it see no change: [The RubyGems.org workflow](https://cutter.setdef.com/docs/v0.10/docs/reference/rubygems_md.html), [Push your gem to RubyGems.org](https://cutter.setdef.com/docs/v0.10/docs/how-to/push-gems_md.html).

### Fixed

- For a project whose `.config/cutter.yml` has no `version-files` key, or that has no settings file, Cutter leaves the files that state its version alone again, as 0.10.1 did: a passing run for trunk releases its commit without a version commit before it, and a run for a tag doesn't read them. 0.10.2 found such files, wrote the version into them in a commit of its own while it released nothing from the run's commit, and stopped a run for a tag whose found files stated another version, which broke projects that relied on 0.10.1. To have Cutter keep your files in step, list them: [Version files](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#version-files).
- In a repository of two or more packages, you release each package by pushing its tag again, as with 0.10.1: a passing run for trunk releases none of them, and says in a notice which tag to push, such as `invoice/v0.4.0`. 0.10.2 released each package whose changelog listed something new, with no tag pushed, which broke callers that push each package's tag, and held every package back when a file of the artifact sat under no package's tag prefix: [Release one package of several](https://cutter.setdef.com/docs/v0.10/docs/how-to/release-packages_md.html).

## [0.10.2] - 2026-12-07 [YANKED]

### Added

- The version workflow's `versions` output, a JSON object that maps the tag prefix of each package the run names a version for to that version, such as `{"invoice/":"0.4.0","receipt/":"1.3.0"}`, so that in a repository of several packages each package's build reads its own version, as `fromJSON(needs.version.outputs.versions)['invoice/']`, where `version` is empty: [Versions of several packages](https://cutter.setdef.com/docs/v0.10/docs/reference/version_md.html#versions-of-several-packages).
- The release workflow's `releases` output, a JSON object that maps the tag prefix of each release the run published to its `tag`, `version`, and `commit`, or `{}` when it published none, so that a later job reads a package's release as `fromJSON(needs.release.outputs.releases)['invoice/'].version`: [Outputs](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#outputs).
- Cutter finds your version files when `.config/cutter.yml` lists no `version-files`: each `version.rb`, gemspec, `package.json`, `Cargo.toml`, and `pyproject.toml` that states the version of your last release, and the lines of `Gemfile.lock`, `package-lock.json`, `Cargo.lock`, and `uv.lock` that lock them, in your repository or, for a package, under its changelog's folder. The version commit writes them, and a run for a tag checks them, as for files you list. Files that state another version, such as test fixtures, stay as they are, and `version-files: []` keeps no file: [Files Cutter finds](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#files-cutter-finds).

### Changed

- In a repository of two or more packages, a passing run for trunk releases each package whose changelog lists something new, with no tag pushed, where it released none and said to push each package's tag. Each package's release publishes the files in the artifact's folder named by its tag prefix, such as `invoice/`, and a file under no package's prefix holds every package back with a warning, so lay your artifact out by prefix. The `releases` output holds each release, the record step records each in a commit of its own, and a package that something holds back holds back no other. With `release-without-tag: false`, trunk releases nothing, as before: [Several packages from one run](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#several-packages-from-one-run).

### Fixed

- A push of the build cop's revert, or of the release workflow's carried fixes, that GitHub answers with a status of 401 or 404 is a refusal that a person puts right, as one answered with 403 is: the build cop's run files an issue or fails, and the carry step files the line's `can't take carried fixes` issue. git words those two answers as `Authentication failed for` and `repository not found`, with no status in them, and Cutter took the push for a failure that a later run may not meet, so it only warned in every run.
- The build cop never reverts the version commit of Cutter's release workflow, `chore: write v0.4.0 into the version files`, of a project or of several packages, as it never reverts the commit that records a release. A reverted version commit came back with the next passing run, and each cycle cost CI runs and a revert. The build cop reports the commit and says that a person puts the cause right, in the `version-files` declarations or in what the version broke: [What it never reverts](https://cutter.setdef.com/docs/v0.10/docs/reference/build-cop_md.html#what-it-never-reverts).

## [0.10.1] - 2026-12-05

### Added

- The kinds `Gemfile.lock`, `Cargo.lock`, `uv.lock`, and `package-lock.json` in `version-files`, for the lockfiles that state your package's own version, which Bundler, Cargo, and uv refuse to install from once the manifest's version moves without them. `Gemfile.lock`, `Cargo.lock`, and `uv.lock` take the `name` of your package, such as `{path: Cargo.lock, kind: Cargo.lock, name: invoice}`, and Cutter writes its lines alone: `Gemfile.lock`'s under `PATH` and `CHECKSUMS`, and `package-lock.json`'s first `"version"` and the one in its `""` entry: [Declarations](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#declarations).

### Changed

- A version file's `below` text matches a line that starts with it after the spaces and tabs that indent the line, and the search below it ends at the next line indented as that one that starts with the text's first character, so `below: '"": {'` looks inside that object of a JSON file. Where 0.10.0 compared `below` with the line's very start, an indented line now matches too; a `below` that starts unindented ends where it did: [Declarations](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#declarations).

## [0.10.0] - 2026-12-05

### Changed

- **Breaking:** From 1.0.0 on, a project with no `backports` mapping in `.config/cutter.yml`, or no settings file, gets fixes carried onto its older release lines by a default policy, where 0.7.0 through 0.9.3 carried none: a fixed fix goes to the newest line, and a security fix to the newest line of each of the two newest major versions. A `backports` mapping that leaves out `fixed` or `security` gives that kind its default rules, and `end-of-life` caps the default rules too. To carry a kind nowhere, give it an empty list: `backports: {fixed: [], security: []}` turns carrying off. Nothing changes below 1.0.0: [The default policy](https://cutter.setdef.com/docs/v0.10/docs/reference/release_md.html#the-default-policy).

## [0.9.3] - 2026-12-05

### Deprecated

- The `changelog`, `packages`, `record-command`, `title`, and `release-without-tag` inputs of the release workflow, and the `changelog` and `packages` inputs of the version workflow, are deprecated, and a later major version will remove them. Give those settings once, in `.config/cutter.yml`, which both workflows read; `cutter init` writes the file from your workflows' inputs. A run whose inputs give any of them a value other than its default says so in a notice and in the run's summary, once. The input is read as before: [Deprecated settings](https://cutter.setdef.com/docs/v0.9/docs/reference/release_md.html#deprecated-settings).
- `record-command`, as an input and as a key of `.config/cutter.yml`, is deprecated, and a later major version will remove it. `version-files` keeps your project's version files in step before the tag, with no command to run. A run with a record command says so in a notice and in the run's summary, once: [Version files](https://cutter.setdef.com/docs/v0.9/docs/reference/release_md.html#version-files).

## [0.9.2] - 2026-12-05

### Added

- `version-files` in `.config/cutter.yml` lists the files that state your project's version, at the top level for one project and in each entry of `packages` for a package, each by a `kind` Cutter knows (`version.rb`, `gemspec`, `package.json`, `Cargo.toml`, `pyproject.toml`) or by the literal text before and after the version on its line, with an optional line to look below. A passing run for trunk or a release branch that would release a version these files don't state writes it into them in a commit of its own, `chore: write v0.4.0 into the version files`, and releases nothing, and the run of that commit releases the version, so the tree of each tag states the version it is tagged as. Cutter changes no other byte of the files, and runs none of your code to write them: [Version files](https://cutter.setdef.com/docs/v0.9/docs/reference/release_md.html#version-files).
- `cutter init --force` keeps the `version-files` of each package it writes, from the replaced file's entry with the same `prefix`, beside the top-level `version-files` it keeps as it keeps `backports`.

### Changed

- A run for a tag you push releases nothing when a file that `version-files` lists doesn't state the tag's version in the tagged tree, and files the release's issue with a message that names each such file and what it states. Without `version-files`, nothing changes.
- `cutter lint` gives the line and column of a problem in a changelog: in text as `FILE:LINE:COLUMN: message`, in JSON as the integers `line` and `column`, where 0.9.1 gave `null`, and in `--format github` as the `line` and `col` of the error annotation. A problem about a whole file has none.
- `cutter lint` gives the line and column of a problem in `.config/cutter.yml` the same way: the key the problem names, or the item of a list it names, and for a file that isn't YAML, the line and column where the YAML reader stopped, which its message still says too.

## [0.9.1] - 2026-12-05

### Added

- The help of `cutter` and of each command starts with example command lines, and ends with a link to the command's section of the reference. The brief help, shown when you give no command, gives two examples.

### Fixed

- A commit that only rewords an entry under `### Fixed` or `### Security` in `## [Unreleased]` is no fix for the carry step, where 0.9.0 counted the reworded entry as added, so from 1.0.0 on it would have cherry-picked the commit onto your release lines. An entry added in the same stretch of lines as a reworded one counts as reworded too, as for a release, so Cutter doesn't carry that fix, and you cherry-pick it with `git cherry-pick -x`.
- `cutter init --force` keeps the settings it doesn't write, such as `backports`, where 0.9.0 wrote a file without them, and refuses a settings file Cutter can't use, with exit status 2, where 0.9.0 wrote over it.
- `cutter` ends quietly, with exit status 141, when the program reading its output stops reading, as in `cutter lint | head -1`, where 0.9.0 reported an unexpected error and told you to report a problem.
- `cutter help --format` and `cutter help --json` are refused, since `help` writes no document, where 0.9.0 took them and ignored them.
- A word that is no format, as in `cutter lint --format yaml`, is refused with a pointer to the help of that command, `cutter help lint`, which lists the formats it writes, where 0.9.0 pointed to `cutter help`, which can't say which formats a command writes.
- The help of `cutter` and the message of an unexpected error send you to the Cutter forum to ask a question or report a problem, where 0.9.0 named GitHub Issues, which only the project's collaborators can open.
- The build cop no longer reads a CI run that never started as a fault of its setup. When GitHub can't start a workflow, as when a `uses:` line names a reusable workflow at a commit that doesn't resolve, the run ends `failure` with no jobs. The build cop asks GitHub to run none of its failed jobs again, which GitHub refused, so it files no `The build cop's setup stops every run` issue for it. It treats the run as a failed run of its commit, and reverts a commit that leaves CI unable to start, as it reverts any commit that fails, and its summary says the run never started.

## [0.9.0] - 2026-12-05

### Changed

- **Breaking:** Cutter reads `.config/cutter.yml` as Ruby's YAML reader, Psych, does, which follows YAML 1.1, where 0.8.5 read it as YAML 1.2. A plain `yes`, `on`, or `1:30` reads as `true`, `true`, or 5400, and `0o17` or `1e3` as a string, so `release-without-tag: yes` is `true`, and `title: no` is `false`, which `title` refuses. Put such a value in quotes to give an editor that checks the file against its schema, which follows YAML 1.2, and Cutter the same string. A tag, a merge key `<<`, which merges, a key given twice, whose last value wins, as YAML parsers read it, nesting more than 16 deep, and several documents, of which Cutter reads the first, no longer stop a run. A value Psych's `safe_load` refuses stops a run with Psych's words: an alias, and a plain date such as `2027-06-30` or symbol such as `:invoice`, which 0.8.5 read as a string, so write each date in `end-of-life` in quotes. An empty file, or one of comments alone, is refused as a file that is no mapping, where 0.8.5 said it holds no YAML document.

## [0.8.5] - 2026-12-05

### Fixed

- An entry reworded after its release's tag, before the record commit moves it, counts as that release's: no later release lists it, and the record commit takes it out of `## [Unreleased]`, where 0.8.3 counted the reworded entry as new and released a version for it. When Cutter can't tell a new entry from one of the release's reworded or moved, such as an entry written right after a reworded one, it counts the entry as the release's and writes it in the run's summary, and in a warning when the run publishes the release or records it. Add such an entry again under `## [Unreleased]` if it is new.

## [0.8.4] - 2026-12-05

### Added

- Each release publishes Cutter's command line, `cutter`, as an archive for Linux on x86-64 and on ARM64, macOS on Apple silicon, and Windows on x64, each with the Ruby it runs on, so it needs no Ruby installed. `cutter lint` checks `.config/cutter.yml`, and each changelog it lists, by the rules Cutter's workflows apply to them, before you push. `cutter init` writes `.config/cutter.yml` from the inputs your workflows give Cutter's, and lists the inputs to delete, or the jobs to add. [Get the command line](https://cutter.setdef.com/docs/v0.8/docs/how-to/get-cutter_md.html) shows how to download and check it, and [The command line](https://cutter.setdef.com/docs/v0.8/docs/reference/cli_md.html) gives every command, option, exit status, and JSON document.

## [0.8.3] - 2026-12-04

### Fixed

- A run that carries says nothing of a branch such as `release/1.5` that has no tag of its minor version, where 0.8.1 said it takes no fix since the backport policy keeps it living for neither kind. Lines come from your tags, so such a branch is no line.
- A run that carries closes the open issue of a line that your backport policy retired and that has no branch, such as one titled `` `release/1.1` was not cut, and fixes for it wait for you `` from 0.6.2, which 0.8.1 left open since no run looked at the line again.

## [0.8.2] - 2026-12-04

### Fixed

- In a release line's own CI run in which another job failed, the carry step's summary says that the run's other jobs didn't pass, so it carries nothing onto the line, where 0.8.1 said the line waits for its CI run to end.

## [0.8.1] - 2026-12-04

### Fixed

- A backport rule whose N is larger than a 64-bit integer holds, such as `newest-minors: 99999999999999999999`, names every line it would name for any N past the number of lines. 0.7.0 stopped the carry step with an error after the release was published.

## [0.8.0] - 2026-12-04

### Changed

- **Breaking:** A release line's branch is cut from the line's newest tag by the push of the first fix the line takes, in the run that publishes that fix from trunk, where 0.6.2 cut it when a newer minor version released, with nothing on it. Deleting a line's branch no longer retires the line: while the policy names the line, its next fix cuts the branch again. An end-of-life date, or rules that no longer name the line, retire it, and a run that carries says so for each such branch and closes the line's open issue. Cutter files no issue titled `` `release/1.1` was not cut, and fixes for it wait for you `` any more: a push that GitHub refuses there files the line's `` can't take carried fixes `` issue. Close such an issue left open for a line that has no branch and that your policy doesn't keep living, since no run looks at that line again.

## [0.7.0] - 2026-12-04

### Added

- A project's `.config/cutter.yml` can hold its backport policy under a `backports` key: for `### Fixed` fixes and for `### Security` fixes, a list of rules that each name the release lines that take that kind, `newest-minors: N`, `newest-majors: N`, and `released-within-days: N`, and an `end-of-life` date for a line's branch, such as `release/1.0: 2027-06-30`, after which the line takes neither kind. A fix that adds entries under both headings goes to the lines that either kind's rules name. A file that holds only a `backports` key leaves the release and version workflows on their inputs. `schema/cutter.schema.json` describes the key.

### Changed

- **Breaking:** From 1.0.0 on, Cutter carries each fix released from trunk only onto the release lines that the project's backport policy names for the fix's kind, and carries no fix for a project without a `backports` key in `.config/cutter.yml`. 0.6.2 carried every fix onto every line whose branch existed. To keep carrying fixes, add a policy, such as `backports: {fixed: [{newest-minors: 2}], security: [{newest-minors: 2}]}`.
- **Breaking:** A release line's branch is cut from the line's newest tag by the push of the first fix the line takes, in the run that publishes that fix from trunk, where 0.6.2 cut it when a newer minor version released, with nothing on it. Deleting a line's branch no longer retires the line: while the policy names the line, its next fix cuts the branch again. An end-of-life date, or rules that no longer name the line, retire it, and a run that carries says so for each such branch. Cutter files no issue titled `` `release/1.1` was not cut, and fixes for it wait for you `` any more: a push that GitHub refuses there files the line's `` can't take carried fixes `` issue.

## [0.6.2] - 2026-12-04

### Fixed

- A project whose `.config/cutter.yml` holds none of `changelog`, `packages`, `record-command`, `title`, and `release-without-tag`, such as one that keeps only a `build-cop` key in it, keeps the release and version workflows on those inputs. 0.6.1 took all five from the file whenever it existed, so a project that gave `changelog: docs/CHANGELOG.md` in `with:` read `CHANGELOG.md` instead, with no warning. A file that holds any of the five works as before: it alone gives them, and a key it leaves out takes the input's default.

## [0.6.1] - 2026-12-04

### Fixed

- The error for a key in `.config/cutter.yml` that is no setting names at most the key's first 64 characters, in quotes and followed by `...`, where 0.5.1 named the whole key, however long, so one key could put most of the file in the run's log.

## [0.6.0] - 2026-12-04

### Changed

- **Breaking:** Cutter reads `.config/cutter.yml` as YAML 1.2 does, as the editors that check the file against its schema do, where 0.5.0 read it as YAML 1.1. A plain `yes`, `no`, `on`, `off`, `1:30`, `0b101`, or `1_000` is a string, so Cutter refuses `release-without-tag: yes`, which 0.5.0 read as `true`, and `title: no` gives the title `no`, which 0.5.0 refused. A plain `0o17` or `1e3` is a number, so Cutter refuses `title: 1e3`, which 0.5.0 read as the title `1e3`: put it in quotes. A plain date, time, or symbol, such as `2026-12-03` or `:invoice`, is a string, which 0.5.0 refused.

## [0.5.1] - 2026-12-04

### Fixed

- A project whose `.config/cutter.yml` has no `build-cop` key, such as one that keeps only the release and version workflows' settings in it, keeps the build cop on its `branches`, `per-push-workflow`, and `days` inputs in both jobs. 0.5.0 took the inputs' defaults for all three whenever the file existed, so a project that gave `branches: main` in `with:` guarded the default branches instead, and `main` went unguarded with no warning. A file with a `build-cop` key works as before: it alone gives the settings, and a key it leaves out takes the input's default.

## [0.5.0] - 2026-12-04

### Added

- A project can keep the build cop's `branches`, `per-push-workflow`, and `days` settings in `.config/cutter.yml`, under a `build-cop` key, so that its workflow that calls the build cop gives none of them. `branches` is a list of the patterns the input takes, and `days` is a number. When the newest commit of the default branch, from which GitHub runs the build cop, has the file, the `build-cop` job and the `watch` job read those three settings from it alone and ignore the inputs, and a key the file leaves out takes the input's documented default. A run whose file Cutter can't use stops, as a `days` input it can't read does: with `revert: true` it files the `build-cop setup` issue and succeeds, and the `watch` job writes the error and files nothing. The schema in `schema/cutter.schema.json` describes the `build-cop` key too.

### Changed

- Each run of the build cop's `build-cop` job and `watch` job asks GitHub for `.config/cutter.yml` before anything else, so a run with an unreadable `days` input now makes that one request first.

### Fixed

- **Breaking:** Cutter refuses a value with a tag in `.config/cutter.yml`, such as `!!str 1` or `!secret A`, as it refuses any file it can't use, with an error such as `Cutter can't use .config/cutter.yml at 4f2a9c1: it has a tag at line 1, column 8, and Cutter reads none`. 0.4.9 read a tag outside YAML's core schema as if it were absent, and stopped the step with a Ruby error, which could quote the value, for a core tag the value didn't fit, such as `!!float` on a word. To make a value a string, put it in quotes.
- **Breaking:** Cutter refuses a merge key `<<` in `.config/cutter.yml`, quoted or not. 0.4.9 merged the mapping under it, whose keys replaced the settings given before it, so `title: A` followed by `<<: {title: B}` gave the title `B`, where an editor that checks the file against the schema finds a key that is no setting.

## [0.4.9] - 2026-12-04

### Added

- A project can keep the release and version workflows' settings in `.config/cutter.yml` at its repository's root, so that it gives neither workflow the same input twice: `changelog`, `packages`, `record-command`, `title`, and `release-without-tag`, under the names of the inputs they replace, with `packages` as a list of mappings with the keys `prefix` and `changelog`. When the commit a run is for has the file, every step reads those settings from it alone and ignores those inputs, and a key the file leaves out takes the input's documented default. Cutter stops a run whose file it can't use, with an error that gives the key's path, or a line and a column, as it does for a `packages` input it can't read.
- `schema/cutter.schema.json`, a JSON Schema (draft 2020-12) of `.config/cutter.yml`, for editors to complete and check the file.

### Changed

- Each step of the release and version workflows asks GitHub for `.config/cutter.yml` before anything else, so a run for a branch Cutter previews nothing on, and the version workflow's run for a tag, now make that one request where they made none.

## [0.4.8] - 2026-12-03

### Fixed

- A run for your default branch that holds its release, because its commit's workflow files differ from the default branch's and you gave no GitHub App, writes a notice and files no `Cutter can't release a commit whose workflow files differ from the default branch's` issue, since the next commit's run has the default branch's workflow files and releases the held changes by itself. A run for any other branch, such as a release branch, or trunk once `stable` is your default branch, files the issue as before, and an open issue still closes once a run publishes a release.

## [0.4.7] - 2026-12-03

### Changed

- The build cop's `watch` job closes the `build-cop watch` issue only when it starts your build cop workflow, so the issue stays open until a start succeeds. A watch that finds no run to watch closed it, though it started nothing and so learned nothing about the start GitHub refused, and the schedule's run of the build cop has such a watch every half hour.
- The `build-cop watch` issue no longer says to set `watch: false`. A skipped `watch` job closes nothing, so that advice left the issue open until you closed it. Turning `watch` or `revert` off leaves an open issue of Cutter's open for you to close, as [Issues for a person](https://cutter.setdef.com/docs/v0.4/docs/reference/build-cop_md.html#issues-for-a-person) says.
- With `revert: true`, the `watch` job files no issue for a `days` input it can't read, where it filed `build-cop watch`. The `build-cop` job reads the input first and files `build-cop setup` for it, which is the one issue for it. The `watch` job still writes the error annotation and the reason in its summary, and now succeeds, as the `build-cop` job does.

### Fixed

- When GitHub refuses the release workflow's carry step's git fetch of trunk's commits with a status of 401, 403, or 404, as it does for a token that may not read your repository, the step files the issue titled `` `release/1.0` can't be read, and fixes wait for you ``, where it warned in every run. A fetch that fails for another cause, such as a 5xx status or a timeout, still only warns.
- When GitHub refuses the record step's git fetch with a status of 401, 403, or 404, the step files the release's issue, titled ``Cutter can't finish the release of `v0.4.0` ``, where it warned that a later run would record the release, which a later run can't do. A fetch that fails for another cause still only warns.

## [0.4.6] - 2026-12-03

### Fixed

- A run that can't file or list its issues because GitHub failed, as with a status of 5xx, no answer, or a rate limit, no longer says to grant `issues: write` and to turn issues on, which put right nothing. It gives that advice only when GitHub's answer says that the token or the repository refuses issues, with a status of 401, 403, 404, or 410. The run still fails, as before, when it has an issue to file.

## [0.4.5] - 2026-12-03

### Fixed

- The release workflow's carry step files no `` `release/1.1` was not cut, and fixes for it wait for you `` issue for a branch that you cut yourself between the step's check for it and its cut, which GitHub then refuses. It finds the branch, as it does for one that exists at its check. A cut that GitHub refuses while the branch is still missing still files the issue.

## [0.4.4] - 2026-12-03

### Fixed

- With `revert: true`, a run of the build cop that stops for a problem in your setup files the `build-cop setup` issue, which says what to change, and succeeds, where it failed with nothing to tell a person who doesn't open the run. That is a `days` input that is no number from above 0 to 400, an `app-id` without its `app-private-key` secret or a key without its ID, a key that is no RSA private key, and a runner whose git is older than 2.40. A later run that gets past the stop closes the issue. The `watch` job files `build-cop watch` for a `days` input it can't read, and a watch that finds no run to watch closes that issue too. A missing token still fails the run, since it has none to file with, and with `revert: false` every stop fails the run as before.

## [0.4.3] - 2026-12-03

### Fixed

- With `revert: true`, a run of the build cop that stops before it asks GitHub anything files the `build-cop setup` issue, which says what to change, and succeeds, where it failed with nothing to tell a person who doesn't open the run. That is a `days` input that is no number from above 0 to 400, an `app-id` without its `app-private-key` secret or a key without its ID, a key that is no RSA private key, and a runner whose git is older than 2.40. A later run that gets past the stop closes the issue. The `watch` job files `build-cop watch` for a `days` input it can't read, and a watch that finds no run to watch closes that issue too. A missing token still fails the run, since it has none to file with, and with `revert: false` every stop fails the run as before.

## [0.4.2] - 2026-12-03

### Fixed

- A push of carried fixes onto a release line that GitHub refuses in every run, as for a rule on `release/*` that blocks `github-actions[bot]`, a token that may not push, or a GitHub App that isn't installed, files the issue titled `` `release/1.0` can't take carried fixes, and they wait for you ``, where the carry step only warned in every run. A push that fails for a cause a later run may not meet, as another push that came first, a failed connection, or a 5xx status, still only warns, and so does a rate limit on making the App's token.

## [0.4.1] - 2026-12-03

### Added

- The release job writes each line it adds to the run's summary to the job's log too, as plain text, in the same order and with the same words, for a run for a branch and for a tag. A script outside the run, which can't read a summary, reads the lines of the log, such as `4f2a9c1 would release as invoice/v0.4.0` for each package of the `packages` input. A line that holds a name from your repository and could read as a workflow command is written between `::stop-commands::` and its resume lines, so GitHub's runner acts on nothing in it. [The log of a run](https://cutter.setdef.com/docs/v0.4/docs/reference/release_md.html#the-log-of-a-run) says what the log holds.

### Fixed

- A release line whose tip is a revert of a fix Cutter carried, and whose CI run on that tip failed, gets the issue titled `` `release/1.0` is red, and fixes wait for it `` when no fix Cutter carried is left above the line's last passing run for the build cop to revert, where the carry step wrote a notice and no issue told you, and carried nothing more onto the line.

## [0.4.0] - 2026-12-03

### Changed

- **Breaking:** A run of the release workflow for a pushed tag that a GitHub error stops, as a 5xx or a timeout does, files an issue in your repository and succeeds, where it filed nothing and failed. No later run finishes the release of a tag, so the issue, titled ``Cutter can't finish the release of `v0.4.0` ``, says that the release waits for the release job to run again, whatever the error was, and Cutter closes it once a run finds the release published and recorded. The run sets `published` and `record` to `false`, and a job that needs `release` now starts after such a run, where GitHub skipped it for a failed `release` job. A job of yours that publishes anywhere else, such as to a package registry, runs for a release that wasn't made unless you give it `if: needs.release.outputs.published == 'true'`. A run for a branch that GitHub stops still fails and files nothing.

### Fixed

- The release workflow's carry step carries no fix that trunk reverted before the release, when the fix's SHA is in a line `This reverts commit SHA.` in the message of a commit of the release. It carried such a fix, which cost the release line a failed CI run and the build cop's revert.

## [0.3.3] - 2026-12-03

### Changed

- A run of the release workflow for a pushed tag that a GitHub error stops, as a 5xx or a timeout does, files an issue in your repository and succeeds, where it filed nothing and failed. No later run finishes the release of a tag, so the issue, titled ``Cutter can't finish the release of `v0.4.0` ``, says that the release waits for the release job to run again, whatever the error was, and Cutter closes it once a run finds the release published and recorded. The run sets `published` and `record` to `false`, so a job that needs `release` starts: give it `if: needs.release.outputs.published == 'true'`. A run for a branch that GitHub stops still fails and files nothing.
- The issue that a run of the build cop files for a request that GitHub refuses every run is titled `The build cop's setup stops every run`, and the watch's `The build cop's watch stops every run`, where they were titled `GitHub refuses a request that every run of the build cop makes` and `GitHub refuses the build cop's watch`. A later run updates an open issue that has the old title, and leaves its title as it is.

### Fixed

- When GitHub refuses the build cop's git fetch of your repository with a status of 401, 403, or 404, as it does for a token that may not read it, the run files the `build-cop setup` issue and succeeds, or, with `revert: false`, fails, where it warned and succeeded in every run while the branch stayed red. A fetch that fails for another cause, such as a status of 5xx, a timeout, or a network failure, still only warns.

## [0.3.2] - 2026-12-03

### Changed

- When GitHub refuses a request that the record step makes before the record commit with a status of 4xx that asking again doesn't change, as it does for a token that may not read your changelog, the step files the release's issue, as it does for any record that stops for a cause a later run meets again, where it only warned. A 5xx, a rate limit, a request to try again, and a failed connection still only warn.

### Fixed

- When GitHub's rate limit refuses the move of `stable` with a 403, the record step warns and files no issue, as it does for a 429, where it filed one that said GitHub had refused the move for your setup. A later run moves `stable` once the limit clears.

## [0.3.1] - 2026-12-03

### Fixed

- The release workflow's carry step files an issue for a release branch that needs a GitHub App, because its workflow files differ from your default branch's and you gave none or the one you gave can't be used, and for a branch that GitHub refuses to cut, where it wrote a notice or a warning that no issue told. It names the branch as code in the title of each issue it files, so that a package's tag prefix with an `@` in it mentions nobody. It closes the issue of a branch only when the CI run on the branch's tip passed, where it closed it for a run that hadn't ended, and filed it again when the run failed, and for a branch that you cut yourself before the release that begins it, where it closed the issue and then updated it, which left the problem in a closed issue. It creates a release branch and never moves one, where a branch that you cut between its check and its cut was moved to the tag.

## [0.3.0] - 2026-12-03

### Added

- **Breaking:** From a project's 1.0.0 on, the release workflow carries each fix onto every release line, with no person involved. A run that publishes a minor or major version above 1.0.0 from trunk creates the branch `release/X.Y` of the minor version before it, or a package's `<prefix>release/X.Y`, from that version's newest tag, and starts your CI workflow there. A run that publishes a release from trunk cherry-picks each fix in it with `-x` onto every such branch whose CI run on its tip passed, writes the fix's entries into the branch's changelog, pushes, and starts your CI workflow there, so that the branch's passing run releases the patch; a run for a release branch carries onto it every fix it lacks. A fix is a commit that adds entries under `### Fixed` or `### Security`, and none under another heading or marked breaking. A fix whose cherry-pick conflicts, or that the branch has already, is skipped, and a branch whose CI run on its tip failed, with no fix Cutter carried as its tip, gets no fix and an issue. Where a branch's workflow files differ from your default branch's, it pushes with the GitHub App, and without one carries nothing there. It is breaking because the release job now creates and pushes to your `release/X.Y` branches, which it left to you, and no input turns that off: to keep a fix off a branch, cherry-pick it there with `-x` and revert it, and to retire a branch, delete it.

### Fixed

- The title of an issue that Cutter files for a branch or a tag shows the name as code, such as ``The build cop can't put `trunk` right``, so that a name with an `@` or a `#` in it mentions nobody and refers to no other issue.
- A run closes every open issue of a problem it finds gone, where it closed only the first, so that an issue that two runs at once filed for one problem no longer stays open.

## [0.2.0] - 2026-12-03

### Added

- The version workflow, `version.yml`, which a job early in a project's CI workflow calls with `uses:`, so that its build jobs build with the version the run would release as. Its `version`, `tag`, and `commit` outputs name a tag's version in a run for the tag, without asking GitHub anything, and the version the commit would release as in a run for `trunk` or a release branch, as the release workflow previews it. They are empty when there is no such version, for any other branch, when GitHub fails, which is a warning, and on a branch run with two or more packages. It takes the release workflow's `changelog` and `packages` inputs, and uploads an artifact named `cutter-version` to the run.
- A run of the release workflow for `trunk` or a release branch releases its commit once every other job of the run passed, when its changelog lists something new for a version a tag on the commit could release, with no tag pushed and no second CI run. It tags the commit with an annotated tag of that version, publishes the files the run built, records the release, and moves `stable`, as a run for a pushed tag does, and its outputs say so, with `published` and `record` set to `true`. It releases only when the run's version workflow named that version, at the same commit of Cutter and with the same `changelog` and `packages` inputs, and otherwise releases nothing and says why in a notice or a warning; a run with no version workflow releases nothing, and its notice says how to add one. It releases nothing from a commit when a tag of the project is on a later commit, or another tag is on the commit, and no package of several from a run for trunk. Where the commit's workflow files differ from those on your default branch, it tags with the GitHub App whose ID the `app-id` input holds, and without one releases nothing from that commit and says so. Cutter never makes `v1.0.0` or a prerelease this way. A tag you push releases through its run as before.
- The release workflow's `artifact` input is optional, and empty by default. With it left out, a run for a tag downloads no artifact and publishes the release with its notes and no files, not even `SHA256SUMS`, for a project that people install from its git tag and that builds nothing to publish. A project that gives the input an artifact's name releases as before, and its release still stops when the artifact holds no file.
- The release workflow's `release-without-tag` input, `true` by default. `false` keeps a run for `trunk` or a release branch from releasing its commit, so that only a tag you push releases.

### Changed

- **Breaking:** The release workflow's job asks for `issues: write`, so the job that calls it grants `issues: write` beside `contents: write` and `actions: write`, and a calling job that doesn't can't start it. A run for a tag that a check stops, a record that stops for a cause a later run meets again or that loses every race, `stable` left behind the highest release, and a run for a branch that can't tag its commit for want of a GitHub App each file an issue in your repository, labeled `cutter`, that says what happened, what Cutter tried, and what to do, and the run succeeds where it failed. A later run updates the open issue rather than filing another, and closes it once it finds the work done. A run that can't file the issue fails, and says to grant `issues: write` and to turn issues on.
- **Breaking:** With `revert: true`, a run of the build cop that leaves a branch red for a person, whose revert GitHub refused or another push beat, or that GitHub refuses a request every run makes, files an issue in your repository, labeled `cutter`, and succeeds where it failed, so grant the job that calls it `issues: write`. The `watch` job does the same for a refusal it meets. A later run updates the open issue, and closes it once the branch has nothing left for a person or the refusal is gone. A run that can't file the issue fails. With `revert: false`, the build cop files nothing, and needs no new permission.
- With `release-without-tag` set to `true`, the release job of a run for `trunk` or a branch whose name holds `release/` waits for any release in progress in the repository, as a run for a tag does, and downloads the run's artifact and the version workflow's record.
- The release step reads the GitHub App's key from the `app-private-key` secret too, and mints a token from it only to tag a commit that the run's token can't.
- A run of the release workflow for a tag whose release GitHub has published, and whose record is finished, succeeds with the notice `GitHub has a release v0.4.0 already, and its record is finished, so this run has nothing left to do`, where it stopped with `GitHub has a release v0.4.0 already` and failed. It does so before it checks the run's other jobs, so a job of that run that failed or never passed no longer fails it.

## [0.1.7] - 2026-12-03

### Changed

- When the build cop's push of a revert loses a race to another push, or git fails to push it and GitHub gives no refusal, the run writes a warning and says in its summary that its next run decides again, and succeeds, where it failed. A refusal from GitHub, and a push that GitHub answers with a status of 401, 403, or 404, as it does for a token that may not push, still fail the run.
- When the build cop's `watch` job can't list the runs it watches, or can't start your build cop workflow, because GitHub answers with a status of 5xx or doesn't answer, the job writes GitHub's answer as a warning and says in its summary that the build cop's schedule runs it again, and succeeds, where it failed. When GitHub answers with a status of 4xx, as it does for a workflow with no `workflow_dispatch` trigger, the job still fails, and its message says that a later run gets the same answer until you put your setup right.
- When a request to GitHub fails, GitHub answers it with a status of 5xx, or a git command fails, as a `git fetch` does, the build cop writes the message as a warning, says in its summary that its next run decides again from GitHub's answers, and succeeds, where it failed with the message and `run the build cop again`. So does a 4xx answer to a request such as deleting a `bisect/` branch. A 4xx answer to a request that every run makes, such as finding or minting the GitHub App's token, listing your CI runs, starting a workflow, creating a `bisect/` branch, or, for a status of 401 or 403, running a run's failed jobs again, still fails the run, and its message says that a later run gets the same answer until you put your setup right. A 403 that GitHub gives for a rate limit warns instead, since it clears with time. A run on a git older than 2.40 still fails.
- When GitHub fails to start your CI workflow after the build cop pushes a revert, or on a `bisect/` branch, with a status of 5xx or no answer, the run writes a warning and a line of its summary that say what its next run does, and succeeds, where it failed. It starts each of your workflows that GitHub doesn't refuse. When GitHub answers with a status of 4xx, as it does for a workflow with no `workflow_dispatch` trigger, the run still fails, after it starts the others.
- From 1.0.0 on, when the record step can't move `stable`, as when GitHub refuses the move or the GitHub App has a problem, it writes why as a warning and in the summary, and succeeds, where it failed. A run of the release job again, or the next run for trunk, moves `stable` while it lags behind the highest release. A message for a refused request ends with `; a later run of the release job moves stable`, where it ended with `; run the release job again to move stable`.
- When the record step can't record a release that GitHub has published, it writes its message as a warning and in the summary, and succeeds, where it failed: a run of the release job again, or the next run for the branch the tag is on, records the release. A message for a cause that a later run can put right ends with `; a later run of the release job records it`, where it ended with `; run the release job again to record it`.
- A run of the release workflow for `trunk`, a `release/X.Y` branch, or a package's release branch finishes the newest release that GitHub published before its commit, where a run for such a branch pushed nothing. When trunk's changelog has no `## [X.Y.Z]` heading for that release, or, from 1.0.0 on, `stable` doesn't point at it while it is the highest release, the run goes on to the record step, which records the release with your `record-command`, starts your CI workflow on each branch it records on, and moves `stable`, as the run for the release's tag does. The run says so in a line of its summary and sets the `record` output to `true`, and its `commit`, `version`, and `tag` outputs still hold what the commit would release as. A run finishes one release at most.
- When GitHub refuses to start your CI workflow on a record commit, the record step writes a warning and a line of the summary that name the commit and say that the branch's next run of your CI workflow tests it, and succeeds, where it failed.

## [0.1.6] - 2026-12-03

### Added

- From 1.0.0 on, each release whose version is higher than that of every other release GitHub has published moves the branch `stable` to the released commit, once the release is recorded, and the first such release creates it. A later release of a lower version, such as a patch from a release branch, leaves `stable` where it is, and so does a package's release. Cutter moves `stable` with force, since the highest release needn't descend from the one before it. When the released commit's workflow files differ from those on your default branch, GitHub refuses the run's token that move: Cutter then moves `stable` with the token of a GitHub App, which the release workflow takes with the build cop's `app-id` input, `app-private-key` secret, and `app-environment` input, and without an App it leaves `stable` where it is, says why in a warning and the summary, and the job succeeds. A run of the release job again for a release that is published and recorded, while `stable` doesn't point at it, moves `stable` and publishes nothing.
- From 1.0.0 on, a package of a repository of several releases a patch tag such as `invoice/v1.0.1` from the release branch `invoice/release/1.0`, which is its tag prefix, then `release/` and the tag's major and minor numbers. Cutter records the release in that package's changelog alone, on that branch with the `record-command` and then on trunk without it, as it does for a repository's one project. A package's tag of any other version still releases from trunk alone.
- With the `packages` input, a run for a branch named a package's tag prefix and then `release/` and two numbers, such as `invoice/release/1.0`, previews that package alone, as a run for a branch previews a repository's one project: the summary has one line, and the `commit`, `version`, and `tag` outputs hold the package's release. A branch of a prefix that the input lacks is one that Cutter previews nothing on, as any other branch is. A run with no `packages` input previews the same branches as before.

### Changed

- A run of the release workflow for a branch that Cutter doesn't release from succeeds, where it stopped with `this workflow runs for trunk, a release/X.Y branch, or a tag, not for the branch ...` and failed. Those are all branches but `trunk`, the `release/X.Y` branches, and, with the `packages` input, each package's release branches, such as `invoice/release/X.Y`. The run writes a notice and a line of the run's summary that say it previews nothing on the branch and list the branches it previews, asks GitHub nothing, and sets the `published` and `record` outputs to `false` and no other. A run for a tag by any event but `push`, and a run for any event but `push` and `workflow_dispatch`, still stop.
- When a package's tag points at a commit that is on none of the branches it releases from, the message gives the package's release branch for a patch from 1.0.0 on, such as `which is on neither trunk nor invoice/release/1.0`. For any other version it says that Cutter releases a package's tag from a release branch only for a patch from 1.0.0 on, where it said that Cutter releases a package's tag from trunk alone.

## [0.1.5] - 2026-12-02

### Added

- With its `app-environment` input, the build cop's job names an environment of your repository, so that you can keep the GitHub App's private key as a secret of that environment, where only the jobs that name it can read it, and pass it as `app-private-key: ${{ secrets.NAME }}`. Cutter's other job, `watch`, names none. The job names the environment with no deployment, so GitHub creates no deployment for it. A wait timer or a required reviewer on the environment applies to every run of the build cop. Empty, the default, means no environment, and the build cop runs as before.

### Changed

- With the GitHub App that its `app-id` input and `app-private-key` secret give it, the build cop has GitHub's runner hide the App's token in the job's log as soon as it mints the token.

### Fixed

- When GitHub answers a request with a body that is no JSON, the run stops as it does for any other failed request, with a message that gives the request and not the body, where it ended with an error that quoted the body in the job's log.

## [0.1.4] - 2026-12-02

### Added

- With `revert: true` and its `watch` input set to `true`, the build cop takes its next step within minutes of the end of a CI run it started itself, such as the run after a revert or a run on a `bisect/` branch, instead of at its next scheduled run. A second job of each build cop run waits for such a run to end, for up to 50 minutes, and then starts your build cop workflow again with `workflow_dispatch`, which that workflow needs in its `on:`. The job holds a runner while it waits.
- With its `app-id` input and `app-private-key` secret, the build cop takes a GitHub App installed on your repository, and reverts a commit that changes a file in `.github/workflows/` instead of reporting it. It also bisects a batch in which a commit, or one after the batch on the branch, changes a workflow file, where it reported the batch. It mints a token of the App, for your repository alone, with Contents and Workflows write, only when it pushes such a revert or creates a `bisect/` branch for such a batch, and does that with the App's token. After a revert pushed with it, GitHub starts the workflows that run on a push, and the build cop starts none. A run given an `app-id` without the key, or the key without an `app-id`, stops before it reads anything.

### Changed

- When a run of the build cop takes more than one step, its `action`, `commit`, and `run` outputs come from the first step that acts on GitHub, by running failed jobs again, pushing a revert or a `bisect/` branch, or deleting `bisect/` branches, and from the first step whose `action` isn't `none` only when no step acts. A report followed by a revert in one run now gives `action` `revert`, where it gave `report`, whether the report is for the per-push workflow's red run and the revert for the CI workflow's red run, or the report is for `release/1.0` and the revert for `trunk`.
- With `revert: true`, a run fails for a branch only when none of the branch's steps in the run runs failed jobs again, pushes a revert, or pushes a `bisect/` branch. A report for the per-push workflow's red run, followed by a revert of the CI workflow's red run on the same branch, used to fail the run, and its line in the summary said that the branch stays red. Now the run succeeds, and the line says why the build cop reported the run, and no more.
- When the build cop runs the failed jobs of a CI run on a `bisect/` branch again, or reports such a run, the summary names the branch and the commit it tests.
- For a failed CI run whose every failed job never got a runner, because GitHub's hosted runners ran out, the build cop now runs the failed jobs again up to two times, where it ran them again once, and then reports the run and leaves it to a person. It never reverts a commit, or bisects, for such a run. A run with any failed job that ran is judged as before. A CI run on a `bisect/` branch gets the same reruns when a job that failed on the branch never got a runner in it, where the build cop reported the run after its first rerun.

### Fixed

- The build cop counts a commit as a revert of another only when the commit's message has the line `This reverts commit SHA.` with the other's SHA, and its files are what `git revert` makes of the other on the commit's parent. A commit whose line only holds the SHA of the commit that broke a branch, or a revert that undid part of its change, no longer makes the build cop leave the branch red, no longer sets the broken commit aside within a batch, and no longer keeps the build cop from reverting the commit itself. A revert made with `git revert` still counts when a person edited its message, but not when a person resolved a conflict in it. The build cop needs git 2.40 or later to judge this, as the `ubuntu-24.04` runners have. On an older git, a run that has to judge whether a commit reverts a commit the run tested stops and says so. The build cop never reverts a commit whose message has such a line, whichever commit the line names and whatever the commit's subject: it reports the commit as a possible revert, and asks git nothing about it. It asks git only about a line that holds the SHA of a commit the run tested.

## [0.1.3] - 2026-12-02

### Added

- With its `per-push-workflow` input, the build cop follows a second workflow that gives each push a run of its own. For a red run of it, the build cop runs the failed jobs again, and when they fail again and the run of the commit's parent passed, it reverts that commit without bisecting. When the parent's run failed, it judges that run first, and while the parent's run hasn't ended, it reverts nothing and says which run it waits for, and when the parent's run ended without passing or failing, such as a run GitHub canceled, it leaves the red run to the CI workflow instead of waiting for it. It judges the per-push workflow's red run on a branch before the CI workflow's, and judges the CI workflow's red run in the same run of the build cop unless the per-push step runs failed jobs again or reverts a commit, so a per-push run that the build cop only reports doesn't hold back the CI workflow's. After a revert it starts both workflows.
- The build cop bisects a failed CI run that tested several commits, instead of reporting it. To try a commit, it pushes the branch `bisect/` and the commit's SHA and starts the CI workflow there, one commit in each of its runs, and judges the commit by the jobs that failed on the branch. As for a red run on the branch, it runs the failed jobs of a CI run on a `bisect/` branch again, waits for a rerun that hasn't ended, and blames the commit only when those jobs fail again, so a flaky job doesn't point it at another commit, and it reports a commit whose job never got a runner, since that job ran none of its code. Once one commit is left, it reverts that commit, or reports it when the commit is the batch's first and its parent fails the same jobs, and deletes the `bisect/` branches. Without a GitHub App, it reports a batch when a commit in it, or after it on the branch, changes a workflow file. With `revert: false`, it pushes no branch and says which commit it would try.

### Changed

- When the commits a failed CI run tested hold a commit and its revert, the build cop sets both aside. When one commit is left, it reverts that one, as for a run that tested one commit, instead of reporting a batch, and when none is left, it reports the run.
- The build cop judges a CI run by its latest attempt that ended `success`, `failure`, or `timed_out`, and reverts a commit only for the failure of an attempt after the first. A rerun of a run's failed jobs that is queued or in progress makes the build cop wait, reverting and rerunning nothing, so a flaky failure no longer gets a good commit reverted before its rerun ends. A rerun that GitHub canceled, such as one a newer push replaced, doesn't count: the build cop runs the failed jobs again, and reports the run to a person when it has 3 attempts. A run whose attempts were all canceled still counts as neither passed nor failed.
- The build cop stops a run, with its usual summary and outputs and a message that gives the value and the range, when its `days` input isn't a number from above 0 to 400, written with digits, an optional point, and an optional exponent, such as `3`, `0.5`, or `1e2`. A `days` above 400, or one written another way, such as `0x10`, used to run, and a value such as `1e999` ended the run with a stack trace.

### Fixed

- A run of the release workflow for a branch no longer names a version that a tag on the commit couldn't release. When the changelog calls for a version whose tag exists already on another commit, such as `v1.0.1` on trunk after a release from `release/1.0`, or for a version the commit's branch can't release, such as `v1.1.0` on `release/1.0`, the summary says `4f2a9c1 can't release as v1.1.0` and why, and the `commit`, `version`, and `tag` outputs are empty, as they are for a changelog that lists nothing new. The run doesn't fail.
- The release workflow stops a run whose `packages` input gives a tag prefix with no letter or digit, such as `-/`, with a message that gives the prefix. A release of such a package was titled with its version alone, since its title is its prefix without the characters at its end that aren't letters or digits.
- The build cop shows the name of a failed job as the text it is. In a run's summary, Markdown in a job's name, such as `*` or `[`, no longer changes how the summary looks, and in a revert's commit message, a job's name stays on one line, so a name with a line break can't add lines to the message.
- The build cop shows every other name from your repository in a run's summary as the text it is, as it does a failed job's: a branch's name, the path of a changed workflow file, the files a revert conflicts in, the `ci-workflow` and `branches` inputs, and the paths and branches in a message about a failed request or a refused push. Markdown in such a name, such as `_` or `<`, no longer changes how the summary looks, and a path with a line break no longer adds lines to it.

## [0.1.2] - 2026-12-02

### Added

- With its `packages` input, the release workflow releases one package of several in a repository. Each line gives a package's tag prefix and its changelog's path, such as `invoice/ gems/invoice/CHANGELOG.md`. A tag such as `invoice/v0.4.0` then releases that package alone, from trunk: its version comes from its changelog and its last tag, the release is titled `invoice 0.4.0`, the record dates its changelog alone, the `record-command` also gets `CUTTER_TAG_PREFIX` and `CUTTER_CHANGELOG`, and the outputs give its tag. A tag that starts with no package's prefix stops the run.
- With the `packages` input, a run for a branch shows in its summary the version each package would release as. With two or more packages, it sets the `commit`, `version`, and `tag` outputs to empty.

### Changed

- The build cop also reports, and never reverts, a record commit whose tag has a prefix before its `v`, such as `chore: record invoice/v0.4.0 in the changelog`.

## [0.1.1] - 2026-12-02

### Added

- From 1.0.0 on, the release workflow releases a tag of a patch version, such as `v1.0.1`, from the branch `release/` and its major and minor numbers, such as `release/1.0`, as well as from `trunk`. It dates the release in that branch's changelog and runs the `record-command` there, then adds the dated section to trunk's changelog in a second commit, where the fix's entry stays under `## [Unreleased]`, and starts the CI workflow on each branch.
- The build cop, `build-cop.yml`, which a workflow of a project's calls with `uses:` after each run of its CI workflow and on a schedule. For each branch it guards, it reads the CI runs of the last few days and writes in the run's summary and its `action`, `commit`, and `run` outputs one next step: nothing for a green branch, a rerun of a red run's failed jobs, or the revert of the one commit a run tested since the branch last passed. It takes the inputs `ci-workflow`, `branches`, `revert`, and `days`. A run that GitHub canceled counts as neither passed nor failed.
- With `revert: false`, the default, the build cop only reports what it would do. With `revert: true`, it runs the failed jobs again, pushes the revert, and starts the CI workflow on the branch.
- The build cop reports, and never reverts, a revert, a record commit of the release workflow, a merge commit, a commit that changes a file in `.github/workflows/`, and a commit whose revert doesn't apply. It reverts nothing for a run whose failed jobs never got a runner. It reports a failed run that tested several commits instead of bisecting them. With `revert: true`, each report fails the run.

### Changed

- A push to a branch named `release/` and two numbers, such as `release/1.0`, no longer stops the release workflow. As for `trunk`, the run's summary and outputs show the version the commit would release as.

### Fixed

- The dated section that the record commit adds to the changelog lists the release's notes, the entries new since the release before it, and no longer an earlier release's entries that the changelog at the tagged commit still listed under `## [Unreleased]`.

## [0.1.0] - 2026-11-28

### Added

- The release workflow, `release.yml`, which the last job of a project's CI workflow calls with `uses:`. For a push of an annotated tag named `v` plus a version, it publishes the run's artifact as a GitHub release of that tag, with a `SHA256SUMS` file for its files, once every other job of the run has passed. It takes the inputs `artifact`, `title`, `changelog`, and `record-command`, and sets the outputs `commit`, `version`, `tag`, `published`, and `record`.
- The release workflow releases only the version that the changelog's `## [Unreleased]` entries call for at the tagged commit, from the last release's version and the kinds of entries listed since it, and only a commit on `trunk`. A release's notes are those entries, under their headings.
- After it publishes, the release workflow dates the release in the changelog on `trunk`, runs the `record-command`, pushes one commit, and starts the project's CI workflow on it. Running the job again records a release that is published but not recorded.
- For a push to `trunk`, the release workflow publishes nothing, and writes in the run's summary and outputs the version the commit would release as.
- A run that can't release stops with a message saying what it found and what to do, and publishes nothing.

[Unreleased]: https://github.com/setdef/Cutter/compare/v3.6.1...HEAD
[3.5.1]: https://github.com/setdef/Cutter/releases/tag/v3.5.1
[3.6.1]: https://github.com/setdef/Cutter/releases/tag/v3.6.1
[3.6.0]: https://github.com/setdef/Cutter/releases/tag/v3.6.0
[3.5.0]: https://github.com/setdef/Cutter/releases/tag/v3.5.0
[3.4.0]: https://github.com/setdef/Cutter/releases/tag/v3.4.0
[3.3.4]: https://github.com/setdef/Cutter/releases/tag/v3.3.4
[3.3.3]: https://github.com/setdef/Cutter/releases/tag/v3.3.3
[3.3.2]: https://github.com/setdef/Cutter/releases/tag/v3.3.2
[3.2.7]: https://github.com/setdef/Cutter/releases/tag/v3.2.7
[3.2.6]: https://github.com/setdef/Cutter/releases/tag/v3.2.6
[3.3.1]: https://github.com/setdef/Cutter/releases/tag/v3.3.1
[3.3.0]: https://github.com/setdef/Cutter/releases/tag/v3.3.0
[3.1.5]: https://github.com/setdef/Cutter/releases/tag/v3.1.5
[3.2.5]: https://github.com/setdef/Cutter/releases/tag/v3.2.5
[3.2.4]: https://github.com/setdef/Cutter/releases/tag/v3.2.4
[3.1.4]: https://github.com/setdef/Cutter/releases/tag/v3.1.4
[3.2.3]: https://github.com/setdef/Cutter/releases/tag/v3.2.3
[3.1.3]: https://github.com/setdef/Cutter/releases/tag/v3.1.3
[3.2.2]: https://github.com/setdef/Cutter/releases/tag/v3.2.2
[3.1.2]: https://github.com/setdef/Cutter/releases/tag/v3.1.2
[3.0.1]: https://github.com/setdef/Cutter/releases/tag/v3.0.1
[3.2.1]: https://github.com/setdef/Cutter/releases/tag/v3.2.1
[3.1.1]: https://github.com/setdef/Cutter/releases/tag/v3.1.1
[3.2.0]: https://github.com/setdef/Cutter/releases/tag/v3.2.0
[3.1.0]: https://github.com/setdef/Cutter/releases/tag/v3.1.0
[3.0.0]: https://github.com/setdef/Cutter/releases/tag/v3.0.0
[2.9.2]: https://github.com/setdef/Cutter/releases/tag/v2.9.2
[2.11.3]: https://github.com/setdef/Cutter/releases/tag/v2.11.3
[2.12.3]: https://github.com/setdef/Cutter/releases/tag/v2.12.3
[2.11.2]: https://github.com/setdef/Cutter/releases/tag/v2.11.2
[2.12.2]: https://github.com/setdef/Cutter/releases/tag/v2.12.2
[2.12.1]: https://github.com/setdef/Cutter/releases/tag/v2.12.1
[2.11.1]: https://github.com/setdef/Cutter/releases/tag/v2.11.1
[2.12.0]: https://github.com/setdef/Cutter/releases/tag/v2.12.0
[2.10.3]: https://github.com/setdef/Cutter/releases/tag/v2.10.3
[2.11.0]: https://github.com/setdef/Cutter/releases/tag/v2.11.0
[2.10.2]: https://github.com/setdef/Cutter/releases/tag/v2.10.2
[2.10.1]: https://github.com/setdef/Cutter/releases/tag/v2.10.1
[2.9.1]: https://github.com/setdef/Cutter/releases/tag/v2.9.1
[2.10.0]: https://github.com/setdef/Cutter/releases/tag/v2.10.0
[2.9.0]: https://github.com/setdef/Cutter/releases/tag/v2.9.0
[2.8.0]: https://github.com/setdef/Cutter/releases/tag/v2.8.0
[2.6.1]: https://github.com/setdef/Cutter/releases/tag/v2.6.1
[2.7.0]: https://github.com/setdef/Cutter/releases/tag/v2.7.0
[2.5.1]: https://github.com/setdef/Cutter/releases/tag/v2.5.1
[2.6.0]: https://github.com/setdef/Cutter/releases/tag/v2.6.0
[2.5.0]: https://github.com/setdef/Cutter/releases/tag/v2.5.0
[2.4.0]: https://github.com/setdef/Cutter/releases/tag/v2.4.0
[2.3.0]: https://github.com/setdef/Cutter/releases/tag/v2.3.0
[2.2.3]: https://github.com/setdef/Cutter/releases/tag/v2.2.3
[2.2.2]: https://github.com/setdef/Cutter/releases/tag/v2.2.2
[2.2.1]: https://github.com/setdef/Cutter/releases/tag/v2.2.1
[2.1.3]: https://github.com/setdef/Cutter/releases/tag/v2.1.3
[2.2.0]: https://github.com/setdef/Cutter/releases/tag/v2.2.0
[2.1.2]: https://github.com/setdef/Cutter/releases/tag/v2.1.2
[2.1.1]: https://github.com/setdef/Cutter/releases/tag/v2.1.1
[2.1.0]: https://github.com/setdef/Cutter/releases/tag/v2.1.0
[2.0.0]: https://github.com/setdef/Cutter/releases/tag/v2.0.0
[1.1.0]: https://github.com/setdef/Cutter/releases/tag/v1.1.0
[1.0.0]: https://github.com/setdef/Cutter/releases/tag/v1.0.0
[0.10.26]: https://github.com/setdef/Cutter/releases/tag/v0.10.26
[0.10.25]: https://github.com/setdef/Cutter/releases/tag/v0.10.25
[0.10.24]: https://github.com/setdef/Cutter/releases/tag/v0.10.24
[0.10.23]: https://github.com/setdef/Cutter/releases/tag/v0.10.23
[0.10.22]: https://github.com/setdef/Cutter/releases/tag/v0.10.22
[0.10.21]: https://github.com/setdef/Cutter/releases/tag/v0.10.21
[0.10.20]: https://github.com/setdef/Cutter/releases/tag/v0.10.20
[0.10.19]: https://github.com/setdef/Cutter/releases/tag/v0.10.19
[0.10.18]: https://github.com/setdef/Cutter/releases/tag/v0.10.18
[0.10.17]: https://github.com/setdef/Cutter/releases/tag/v0.10.17
[0.10.16]: https://github.com/setdef/Cutter/releases/tag/v0.10.16
[0.10.15]: https://github.com/setdef/Cutter/releases/tag/v0.10.15
[0.10.14]: https://github.com/setdef/Cutter/releases/tag/v0.10.14
[0.10.13]: https://github.com/setdef/Cutter/releases/tag/v0.10.13
[0.10.12]: https://github.com/setdef/Cutter/releases/tag/v0.10.12
[0.10.11]: https://github.com/setdef/Cutter/releases/tag/v0.10.11
[0.10.10]: https://github.com/setdef/Cutter/releases/tag/v0.10.10
[0.10.9]: https://github.com/setdef/Cutter/releases/tag/v0.10.9
[0.10.8]: https://github.com/setdef/Cutter/releases/tag/v0.10.8
[0.10.7]: https://github.com/setdef/Cutter/releases/tag/v0.10.7
[0.10.6]: https://github.com/setdef/Cutter/releases/tag/v0.10.6
[0.10.5]: https://github.com/setdef/Cutter/releases/tag/v0.10.5
[0.10.4]: https://github.com/setdef/Cutter/releases/tag/v0.10.4
[0.10.3]: https://github.com/setdef/Cutter/releases/tag/v0.10.3
[0.10.2]: https://github.com/setdef/Cutter/releases/tag/v0.10.2
[0.10.1]: https://github.com/setdef/Cutter/releases/tag/v0.10.1
[0.10.0]: https://github.com/setdef/Cutter/releases/tag/v0.10.0
[0.9.3]: https://github.com/setdef/Cutter/releases/tag/v0.9.3
[0.9.2]: https://github.com/setdef/Cutter/releases/tag/v0.9.2
[0.9.1]: https://github.com/setdef/Cutter/releases/tag/v0.9.1
[0.9.0]: https://github.com/setdef/Cutter/releases/tag/v0.9.0
[0.8.5]: https://github.com/setdef/Cutter/releases/tag/v0.8.5
[0.8.4]: https://github.com/setdef/Cutter/releases/tag/v0.8.4
[0.8.3]: https://github.com/setdef/Cutter/releases/tag/v0.8.3
[0.8.2]: https://github.com/setdef/Cutter/releases/tag/v0.8.2
[0.8.1]: https://github.com/setdef/Cutter/releases/tag/v0.8.1
[0.8.0]: https://github.com/setdef/Cutter/releases/tag/v0.8.0
[0.7.0]: https://github.com/setdef/Cutter/releases/tag/v0.7.0
[0.6.2]: https://github.com/setdef/Cutter/releases/tag/v0.6.2
[0.6.1]: https://github.com/setdef/Cutter/releases/tag/v0.6.1
[0.6.0]: https://github.com/setdef/Cutter/releases/tag/v0.6.0
[0.5.1]: https://github.com/setdef/Cutter/releases/tag/v0.5.1
[0.5.0]: https://github.com/setdef/Cutter/releases/tag/v0.5.0
[0.4.9]: https://github.com/setdef/Cutter/releases/tag/v0.4.9
[0.4.8]: https://github.com/setdef/Cutter/releases/tag/v0.4.8
[0.4.7]: https://github.com/setdef/Cutter/releases/tag/v0.4.7
[0.4.6]: https://github.com/setdef/Cutter/releases/tag/v0.4.6
[0.4.5]: https://github.com/setdef/Cutter/releases/tag/v0.4.5
[0.4.4]: https://github.com/setdef/Cutter/releases/tag/v0.4.4
[0.4.3]: https://github.com/setdef/Cutter/releases/tag/v0.4.3
[0.4.2]: https://github.com/setdef/Cutter/releases/tag/v0.4.2
[0.4.1]: https://github.com/setdef/Cutter/releases/tag/v0.4.1
[0.4.0]: https://github.com/setdef/Cutter/releases/tag/v0.4.0
[0.3.3]: https://github.com/setdef/Cutter/releases/tag/v0.3.3
[0.3.2]: https://github.com/setdef/Cutter/releases/tag/v0.3.2
[0.3.1]: https://github.com/setdef/Cutter/releases/tag/v0.3.1
[0.3.0]: https://github.com/setdef/Cutter/releases/tag/v0.3.0
[0.2.0]: https://github.com/setdef/Cutter/releases/tag/v0.2.0
[0.1.7]: https://github.com/setdef/Cutter/releases/tag/v0.1.7
[0.1.6]: https://github.com/setdef/Cutter/releases/tag/v0.1.6
[0.1.5]: https://github.com/setdef/Cutter/releases/tag/v0.1.5
[0.1.4]: https://github.com/setdef/Cutter/releases/tag/v0.1.4
[0.1.3]: https://github.com/setdef/Cutter/releases/tag/v0.1.3
[0.1.2]: https://github.com/setdef/Cutter/releases/tag/v0.1.2
[0.1.1]: https://github.com/setdef/Cutter/releases/tag/v0.1.1
[0.1.0]: https://github.com/setdef/Cutter/releases/tag/v0.1.0
