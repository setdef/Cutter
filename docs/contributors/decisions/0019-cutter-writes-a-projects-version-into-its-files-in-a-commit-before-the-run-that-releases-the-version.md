---
status: accepted
date: 2026-12-26
deciders: "The maintainer accepted the requirement in [setdef/Cutter#98](https://github.com/setdef/Cutter/issues/98). The project's architect, an AI agent, set the options and chose the version commit."
---

# Cutter writes a project's version into its files in a commit before the run that releases the version

## Context and Problem Statement

The CI run that tested a commit releases it, and no release commit lands before the tag ([ADR 0017](0017-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md)). Someone who installs a project from its tag reads the tagged tree, and a tag can point only at a commit that exists, so that tree states its version only when a commit before the tag wrote it. Cutter used to raise a project's version files after the release, and a gem installed from the tag `ferro-rfd/v0.7.6` loaded `VERSION == "0.7.5"` ([setdef/Ferro#290](https://github.com/setdef/Ferro/issues/290)). Which commit writes a project's version into its files, and who writes it?

## Decision Drivers

* A tagged tree states the version it is tagged as, for every project and every package, with no person and no `record-command` ([setdef/Cutter#98](https://github.com/setdef/Cutter/issues/98)).
* The run that tested a commit releases it, and no second CI run of a commit takes part in its release (ADR 0017).
* Until a release is published, the release job runs none of the caller's code ([The caller's repository, through the API until the record](../design/release.md#the-callers-repository-through-the-api-until-the-record)).
* Cutter does routine work without a person, and holds in one place what each project would otherwise copy ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)).

## Considered Options

1. A version commit. A run releases a version only from a commit whose version files state it. When a passing run for trunk or a release branch calls for a version that those files don't state, Cutter releases nothing from that commit, and writes the version into the files in a commit on the branch. The run of that commit, or of a later one, releases the version.
2. A release commit that raises the files, and a tag on it.
3. The version only in what the build makes.
4. Contributors raise the files with the changelog entry, and a CI job checks them.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that makes the tagged tree state its version while the run that tested a commit releases it. Option 2 lost because the tag points at a commit that no CI run tested, unless the release waits for that commit's run, which has to land on a busy tip first ([Why there is no release commit](../../explanation/releases.md#why-there-is-no-release-commit)). Option 3 lost because it is the problem: every tagged tree states the version of the release before it. Option 4 lost because a person raises the files for each version, and each project keeps a copy of the check.

How Cutter learns which files state the version, when it writes them, and with which token are in [Version files](../design/release.md#version-files), in the release workflow's design.

Confidence: option 1 works on GitHub, on trunk and on a release branch, with the run's token. In setdef/cutter-probe, [a run for trunk](https://github.com/setdef/cutter-probe/actions/runs/51863073645) wrote 1.2.0 into the version file and started CI, and [the run of that commit](https://github.com/setdef/cutter-probe/actions/runs/51863143006) released it. [A run for `release/1.2`](https://github.com/setdef/cutter-probe/actions/runs/51864116406) and [the next](https://github.com/setdef/cutter-probe/actions/runs/51864191508) did the same for 1.2.1. A version commit pushed with a GitHub App's token is proven against a fake of GitHub's answers alone. No recorded comparison measures the options against each other.

### Consequences

* Good, because a tree that Cutter releases states its version, whether Cutter or a person tagged it, for each package whose files the project declares or Cutter finds.
* Good, because no person raises a version, and no project copies a check.
* Good, because Cutter reads and writes the files itself, so none of the caller's code runs before the release.
* Bad, for the people who operate a calling project, because each new version costs one CI run more, and its release waits for that run.
* Bad, because a commit Cutter writes lands on the branch for each new version, beside the record commit after each release, and the build cop judges its run as any other.
* Bad, for a person who pushes a tag, because a tag on a commit whose version files don't state its version releases nothing and uses its version up. The person raises the files first, as for 1.0.0.
* Bad, for Cutter's maintainers, because Cutter has to follow where each ecosystem's tools state a version, and how they spell it.

### Confirmation

These tests fail when the code departs from the decision:

* `test_writes_the_version_into_the_declared_files_and_releases_nothing` and `test_releases_a_commit_whose_files_state_its_version`, in [`test/cutter/version_commit_test.rb`](../../../test/cutter/version_commit_test.rb), and `test_writes_the_version_into_the_files_it_finds_and_releases_nothing`, in [`test/cutter/version_commit_found_test.rb`](../../../test/cutter/version_commit_found_test.rb), when a run releases a commit whose files state another version, or holds one whose files state it.
* `test_starts_the_workflow_on_trunk_and_tags_nothing`, in [`test/exe/release_version_commit_test.rb`](../../../test/exe/release_version_commit_test.rb), when Cutter doesn't start CI on a version commit, or the run that wrote it makes a tag.
* `test_stops_a_tag_whose_tree_states_another_version_and_says_what_it_states`, in [`test/cutter/version_files_tag_test.rb`](../../../test/cutter/version_files_tag_test.rb), when a run for a pushed tag releases a tree that states another version.

## More Information

What a calling project does is in [Version files](../../reference/release.md#version-files), in the release workflow's reference. Revisit the decision if GitHub refuses a version commit that Cutter may push by the rule of ADR 0017, or doesn't run CI on one.
