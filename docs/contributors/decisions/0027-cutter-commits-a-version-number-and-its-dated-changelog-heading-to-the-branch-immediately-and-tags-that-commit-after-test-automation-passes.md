---
status: accepted
date: 2026-12-27
deciders: "The maintainer decided this, and the decision cannot be overridden without them."
---

# Cutter commits a version number and its dated changelog heading to the branch immediately, and tags that commit after test automation passes

## Context and Problem Statement

People install some projects from a git tag, and read the changelog there. They find the right version number and a dated heading for the release only when both were committed before the tag, because a tag can point only at a commit that exists. A gem installed from the tag `ferro-rfd/v0.7.6` once loaded `VERSION == "0.7.5"` ([setdef/Ferro#290](https://github.com/setdef/Ferro/issues/290)).

Cutter automates what setdef did by hand in RatatuiRuby: a person changed the version number and the changelog in one commit, pushed it, waited for automated tests, and tagged it ([RatatuiRuby's release guide](https://github.com/setdef/RatatuiRuby/blob/v1.5.2/doc/contributors/releasing.md)). Cutter 2.2.0 committed the version number before the tag, and dated the changelog in another commit after the release. Cutter 2.11.0 could also tag a commit that is on no branch. With either, someone who opens the changelog at a tag finds that release's changes under `## [Unreleased]`. Which commit does Cutter tag, what is in it, and when does Cutter make it?

## Decision Drivers

* A project must not have to state its version number in its source.
* Someone who checks out a tag must find that release's changes under a dated heading, and its version number wherever the source states one.
* They must also find what the project's `record-command` changes for a release, such as a generated page.
* The tagged commit's test automation must run with all its changes.
* The commit must be tagged on trunk, or on a release branch for a backport, as in [trunk-based development](https://trunkbaseddevelopment.com/release-from-trunk/).
* Test automation must run and pass on the whole commit before Cutter may tag it.
* A release must only take one full test automation run when nothing fails.
* When automated tests fail, the version number must stay unused for the next release.
* Cutter must release every project in the same way, and must not let a project choose another.
* Releasing code that passes automated tests must not require human or agent intervention, except for 1.0.0 ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)).

## Considered Options

1. When someone pushes a new changelog entry, Cutter pushes one commit to the branch before the tests run (or cancels the GitHub Actions run if the push was too late). In it, Cutter writes the version number, dates the heading, and includes what the project's [`record-command`](../../reference/settings.md#record-command) changes. Test automation runs for that commit, and Cutter tags it once the tests pass.
2. Cutter pushes the same commit only after automated tests have passed for the commits before it.
3. Cutter pushes the same commit together with its tag.
4. Cutter makes a commit with the version number alone, on top of the tested commit, which is in no branch, and tags the commit. Cutter dates the changelog on trunk after the release.
5. Cutter pushes a commit with the version number alone to the branch, and tags it once automated tests pass. Cutter dates the changelog on trunk after the release.
6. Nobody commits the version number to the source. Cutter tags the commit that passed its automated tests, and the project's GitHub Actions job writes the version number into the package while building it.
7. Cutter follows option 1 on trunk below 1.0.0. From 1.0.0 on, it cuts a release branch for each new minor version, and commits and tags there.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that meets every driver.

* Option 2 lost because each release takes two full GitHub Actions runs.
* Option 3 lost because GitHub Actions can test a commit only after someone pushes it. The tag would exist before automated tests passed, and a failure would use the version number up.
* Option 4 lost because the tagged commit might not be on a branch, because automation tests everything in it except the version number, and because the changelog at the tag has the release's changes under `## [Unreleased]`.
* Option 5 lost for the same fault in the changelog, and because each release takes two full GitHub Actions runs.
* Option 6 lost because someone who installs a project from its tag gets the wrong version number. The authors of trunkbaseddevelopment.com [recommend this option](https://trunkbaseddevelopment.com/youre-doing-it-wrong/), and Cutter departs from their advice here.
* Option 7 lost because nobody needs a release branch until a version takes a backport, and Cutter can cut one from the version's tag then ([Late creation of release branches](https://trunkbaseddevelopment.com/branch-for-release/#late-creation-of-release-branches)).

**Releasing trunk's work.** Cutter must start every release except 1.0.0. The commit, its dated heading, and its tag must be on trunk, for every version except backports. Where the source states the version number, Cutter must write the new version number in the same commit. For a pre-release, Cutter must not add a heading: its changes must stay under `## [Unreleased]` until the final version.

**Backports.** A fix must land on trunk first, and Cutter must cherry-pick it onto the release branch. Cutter must not cut a release branch until a version first receives a backport, and must cut it from that version's newest tag. The commit, its dated changelog heading, and its tag must be on the release branch, and Cutter must then copy the dated changelog section to trunk's changelog. By default, Cutter must backport to minor versions from 1.0.0 on, as far back as the project's backport policy allows. With one boolean setting, a project must be able to have the same for versions below 1.0.0.

**`stable`.** From 1.0.0 on, Cutter must keep `stable` at the highest release, and must not move it for a pre-release or for a version below 1.0.0.

**When something fails.** When automated tests fail on Cutter's commit, Cutter must revert that commit before it reverts any other. When someone has changed one of those files since and the revert has conflicts Cutter can't resolve, it must file an issue. When the `record-command` fails, it must file an issue, and must neither commit nor release anything. Cutter must not start a version while the branch is red, or while it has yet to tag or undo the previous version.

How it works is in [the release workflow's design](../design/release.md) and [the build cop's design](../design/build-cop.md).

Confidence: a person can release this way with one GitHub Actions run. For RatatuiRuby 1.5.2, the maintainer pushed a fix and [a commit](https://github.com/setdef/RatatuiRuby/commit/10dd18004dd55d6596c05673768f65f6c1328e03) with the version number and the changelog together, and [one run](https://github.com/setdef/RatatuiRuby/actions/runs/38211404726) tested both. In setdef/cutter-probe, Cutter pushed a commit with the version number to trunk and started [one automated test suite run](https://github.com/setdef/cutter-probe/actions/runs/51863073645), and released that commit in [the next](https://github.com/setdef/cutter-probe/actions/runs/51863143006). Unproven: that Cutter can push the commit before the tests, with or without a `record-command`, and undo it when automated tests fail. No recorded comparison measures the options against each other.

### Consequences

* Good, because people who check out a tag, or install from it, get the right version number and a dated changelog.
* Good, because `git describe` and `git pull` find every tag, since each one is on trunk or a release branch.
* Good, because Cutter pushes one commit for a release from trunk, where before it pushed two.
* Good, for the people who operate a calling project, because Cutter commits onto trunk. When a contributor's commit is broken, the release waits until Cutter's build cop or a person puts the branch right.
* Neutral, for people who read the branch, because they see a release's version number and its date early, before automated tests prove it and before its release assets are built and published, but see both disappear when automated tests fail.
* Neutral, for the people who operate a calling project, because Cutter runs their `record-command` quickly, before automation has tested the code it runs on, but Cutter will not tag or publish releases for any such commit whose automated tests fail.
* Bad, for the people who operate a calling project, because Cutter adds two commits to the branch when someone pushes a broken change with a changelog entry: the one with the version number, and the one that undoes it.
* Bad, for Cutter's reputation, because this is a major reversal of a released strategy within a day of Cutter v1.0.0 releasing.
* Bad, for Cutter's maintainers, because `git revert` can't always undo Cutter's commit once someone has changed the changelog after it, so the build cop needs code for that.

### Confirmation

These tests fail when the code departs from the decision:

* [`test/cutter/prepare_command_test.rb`](../../../test/cutter/prepare_command_test.rb), when Cutter's commit isn't on the branch's newest one, or lacks the version number or the dated heading, and [`test/cutter/prepare_command_trouble_test.rb`](../../../test/cutter/prepare_command_trouble_test.rb), when it lacks what the `record-command` changes, or is made though the command failed.
* [`test/cutter/prepare_command_hold_test.rb`](../../../test/cutter/prepare_command_hold_test.rb), when Cutter starts a version while the branch is red, or while the previous version is neither tagged nor undone.
* `test_leaves_the_changelog_of_a_beta_as_it_is`, in [`test/cutter/prepare_command_kinds_test.rb`](../../../test/cutter/prepare_command_kinds_test.rb), when a pre-release gets a heading.
* [`test/cutter/release_command_test.rb`](../../../test/cutter/release_command_test.rb), when a commit is tagged before every other job of its run passed, or once somebody has reverted it.
* [`test/cutter/build_cop/taken_back_test.rb`](../../../test/cutter/build_cop/taken_back_test.rb) and [`test/cutter/build_cop/clone_own_commit_test.rb`](../../../test/cutter/build_cop/clone_own_commit_test.rb), when the build cop reverts another commit before Cutter's, or can't undo Cutter's beside an entry that somebody added since.
* `test_copies_the_dated_section_of_an_older_version_to_trunk` and `test_moves_stable_from_1_0_0_on_whatever_is_on_it`, in [`test/cutter/release_command_after_test.rb`](../../../test/cutter/release_command_after_test.rb), when trunk doesn't get a backport's section, or `stable` doesn't follow the highest release.
* [`test/exe/prepare_test.rb`](../../../test/exe/prepare_test.rb), when the script, with git and a server for it, doesn't push that one commit.

## More Information

Revisit the decision if GitHub refuses the run's token such a commit, or doesn't run the project's workflows on it.
