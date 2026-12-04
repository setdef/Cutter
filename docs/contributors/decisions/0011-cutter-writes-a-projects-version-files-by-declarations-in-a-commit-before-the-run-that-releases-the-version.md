---
status: proposed
date: 2026-12-04
deciders: "The maintainer accepted the requirement that [setdef/Cutter#98](https://github.com/setdef/Cutter/issues/98) records: Cutter keeps the files that state a project's version in step with the version it releases, with no person and no `record-command`, and a project adds a kind of version file that Cutter doesn't know without a change to Cutter. #98 replaces the question in [#90](https://github.com/setdef/Cutter/issues/90). The project's architect, an AI agent, chose the version commit and the declarations, and set the options below. No other weighing is recorded."
---

# Cutter writes a project's version files by declarations, in a commit before the run that releases the version

## Context and Problem Statement

By [ADR 0010](0010-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md), the CI run that tested a commit releases it, and no release commit lands before the tag. Cutter raises a project's version files only afterward, in the record commit, through the caller's `record-command`, so every tagged tree states the version of the release before it. Someone who installs a project from its tag reads that tree: in [setdef/Ferro#290](https://github.com/setdef/Ferro/issues/290), a gem installed from the tag `ferro-rfd/v0.7.6` loads `VERSION == "0.7.5"`, and the install line of its README has the tag `ferro-rfd/v0.7.5`. [Check the version file](../../how-to/check-version-file.md) has each such project copy a job that fails a run whose version file disagrees with the version workflow, and has its contributors raise the file with the changelog entry. That job reads one file and `v` tags alone, and each copy drifts from the next (#90).

A tag can point only at a commit that exists, so a tagged tree states its version only when a commit before the tag wrote it. Which commit writes a project's version files, who writes it, and how does Cutter learn where each file states the version?

## Decision Drivers

* A tagged tree states the version it is tagged as, for every project and every package, with no person and no `record-command` (#98).
* Cutter knows how each common kind of version file states its version, a project names the files it keeps, and a project adds a kind Cutter doesn't know without a change to Cutter (#98).
* The run that tested a commit releases it, no second CI run of a commit takes part in its release, and a stored credential that can change workflow files takes part only where GitHub refuses the run's token (ADR 0010).
* Until a release is published, the release job runs none of the caller's code, so nothing the caller committed runs with the token while the checks decide ([The caller's repository, through the API until the record](../design/release.md#the-callers-repository-through-the-api-until-the-record)).
* Cutter does routine work without a person, and holds in one place what each project would otherwise copy ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)).

No other driver is recorded.

## Considered Options

1. A version commit. When a passing run for trunk or a release branch previews a version that the project's declared version files don't state, the release job holds the release and pushes a commit that writes that version into them, without force. Cutter pushes it with the token that ADR 0010's rule gives a push: the run's token where the branch's tip has the default branch's `.github/workflows`, and the App's token otherwise. After a push with the run's token, Cutter starts the caller's CI there with `workflow_dispatch`, as for the record commit, since GitHub starts no workflow for that push. The run for that commit, or for any commit after it, finds its files stating the version, and releases it as any run does. When the push loses a race, Cutter starts again from the branch's tip as it stands, and writes nothing when that tip states the version already. Version kinds are declarations, not code: Cutter ships one for each common kind, which gives the file and where in it the version is, as a line pattern or a key in JSON or TOML, and a project names its files, per package, in `.config/cutter.yml`, by a kind Cutter ships or by a declaration the project writes. Cutter writes only by a declaration, and runs none of the caller's code to do it.
2. A release commit that raises the files, and a tag on it.
3. The version only in what the build makes, as today.
4. Contributors raise the files with the changelog entry, and a CI job checks them, as [Check the version file](../../how-to/check-version-file.md) has each project copy.
5. Plug-ins: code a project ships that Cutter runs to read and write a kind of file Cutter doesn't know.
6. The version commit as in option 1, but pushed only by a run that would release its commit.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that makes the tagged tree state its version while the run that tested a commit releases it. Option 2 lost because the tag points at a commit that no CI run tested, against ADR 0010, unless the release waits for that commit's run, which has to land on a busy tip first, as [Why a release is a tag on a proven commit](../../explanation/releases.md#why-there-is-no-release-commit) says. Option 3 lost because it is the problem: every tagged tree states the version of the release before it (setdef/Ferro#290). Option 4 lost because a person raises the files for each version, and each project keeps a copy of the script, against #98 and the Tao. Option 5 lost because Cutter would run the caller's code, with a token that can push, before the release, where the release job runs none. Option 6 lost because the runs that release no commit would leave the files behind: a run for trunk in a repository of several packages releases none of them ([What holds a release back](../design/release.md#what-holds-a-release-back)), and neither does a run for a caller that sets `release-without-tag` to `false`, so a tag pushed in either would point at a tree that states the previous version, against #98's "every package". Under option 1, every commit from the version commit on states the version, whoever tags it.

The decision makes these sentences of ADR 0010 untrue for a project that declares version files, once built: the driver "No release commit lands before the tag, and nobody waits for the tip of a busy trunk: any commit CI passed can be released", since a passing commit whose files don't state its version is held, and a version commit lands before the tag; the sentence of option 1 that a run for trunk or a release branch whose changelog calls for a version tags and releases the commit it tested, which gains that hold; and the consequence "no release commit comes before the tag". The driver that no second CI run of a commit takes part in its release stays true: the run of the version commit, or of a commit after it, is the first and only run of the commit it releases. ADR 0010 is restated as a new record when the code lands.

Once built, how it works goes in [the release workflow's design](../design/release.md), beside [The record commit](../design/release.md#the-record-commit).

Confidence: no code does this yet, and no recorded comparison measures the options against each other. What option 1 rests on, and what has shown it: a push with the run's token, through a store helper's file, landed on trunk and started no workflow, and GitHub's workflow dispatch endpoint, called with the run's token, started a run ([probe run 46113789001](https://github.com/setdef/Cutter/actions/runs/46113789001)). The release of Cutter 0.2.0 pushed the record commit ff7e9d4 to trunk with the run's token, and [run 47055904229](https://github.com/setdef/Cutter/actions/runs/47055904229), whose event is `workflow_dispatch` and actor `github-actions[bot]`, tested it and passed. GitHub's docs for `GITHUB_TOKEN` say that events the token triggers create no workflow run, except `workflow_dispatch` and `repository_dispatch`, and its REST docs describe the dispatch's `ref` as a branch or tag name, so a dispatched run tests the branch's tip, which holds the version commit's files whenever someone has pushed after it. [setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15) found that GitHub refuses the run's token every ref update, `git push` included, at a commit whose workflow files differ from the default branch's, which is why Cutter pushes the version commit with the App's token there. Unproven, as for the record commit and carried fixes in ADR 0010: that GitHub accepts the run token's push of a version commit to a release branch whose `.github/workflows` is the default branch's, and that `workflow_dispatch` starts CI there ([setdef/Cutter#13](https://github.com/setdef/Cutter/issues/13)); that the App's token may push one where the files differ, including to trunk once `stable` is the default branch, and that its push starts the workflows that run on a push.

### Consequences

* Good, because a tree tagged after the version commit states its version, whether Cutter or a person tagged it, for each package whose files the project declares.
* Good, because no person raises a version, no `record-command` raises one, and no project copies a check.
* Good, because Cutter reads and writes the files by declarations alone, so no code of the caller's runs before the release.
* Bad, for the people who operate a calling project, because each new version costs one CI run more, and its release waits for that run.
* Bad, because a commit Cutter writes lands on trunk for each new version, beside the record commit after each release, and the build cop judges its run as any other.
* Bad, because the next passing run writes back any declared version a person changes by hand, so a tag someone pushes for a version Cutter never previews, as for 1.0.0, needs its files raised by that person on the tagged commit.
* Bad, for Cutter's maintainers, because Cutter edits files of several formats in place and keeps their form, and Ruby 4.0.9's standard library, the only one ADR 0002 allows at run time, has a JSON parser and no TOML parser, so Cutter carries the code to find a TOML key.
* Bad, for a caller with a release branch whose workflow files differ from the default branch's, or with `stable` as the default branch, because without an App Cutter pushes no version commit there, as it makes no tag there.

### Confirmation

Nothing checks it yet, since no code does it. Once built, the release step's tests will fail when a passing run whose declared files don't state its previewed version releases that commit or pushes no version commit, when Cutter pushes with another token than ADR 0010's rule gives, when a push with the run's token starts no CI, and when a lost race writes a second version commit. The tests in `test/exe/` run Cutter's scripts in a child Ruby that loads no gem ([ADR 0002](0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md)), and nothing automated will check that a declaration runs no code of the caller's.

## More Information

How common ecosystems state a version, checked on 2026-12-04 in their documentation, which the shipped declarations follow: RubyGems requires a gemspec's `version` (`spec.version = '0.4.1'`), and `bundle gem` makes `lib/NAME/version.rb`, which defines a `VERSION` constant the gemspec uses, while Cutter's [`record-command`](../../reference/release.md#record-command) example raises the gem's line in `Gemfile.lock` too. npm reads `version` in `package.json`, and `package-lock.json` has a `version` that matches it. Cargo reads `version` under `[package]` in `Cargo.toml`, or from `[workspace.package]` in the workspace's root when a package's manifest has `version.workspace = true`. The `pyproject.toml` specification puts `version` in the `[project]` table, or listed in `dynamic` for a build back-end to provide. So one kind can state the version in more than one file, and a file of another package, which is why a project names its files and a declaration holds a file's path and a place in it. The install line of a README that has a release's tag, as in setdef/Ferro#290, is such a place too.

Revisit the decision if GitHub refuses a version commit that its token rule allows, or starts no CI for it.
