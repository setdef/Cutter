---
status: accepted
date: 2026-12-02
deciders: "The project's architect, an AI agent, chose the mechanism, and chose a tag ruleset that targets exactly `v1.0.0` to keep that release to a person. The maintainer set its constraints: no way around the refusal in [setdef/stryker_for_ruby#109](https://github.com/setdef/stryker_for_ruby/issues/109); a release of 1.0.0 that only a person can make, which he accepted as a pushed tag that GitHub can restrict; and every release after 1.0.0 made as releases before it are, by whoever may push tags. The first slice of the work is [setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2)."
---

# A release runs as the last job of the calling project's CI run for a tag, from that existing tag, with the run's token

## Context and Problem Statement

Each of setdef's repositories released differently, by accident, and one way failed. setdef/stryker_for_ruby's release workflow named a target commit when it created the GitHub release. GitHub refuses that request from a run's `GITHUB_TOKEN` when the target commit changes a file under `.github/workflows/` compared with the default branch, so GitHub refused the release of any commit behind a trunk that had changed its workflows ([setdef/stryker_for_ruby#109](https://github.com/setdef/stryker_for_ruby/issues/109), which quotes GitHub's REST docs). Which workflow makes the tag and the release, with which credential, and what does the release publish?

## Decision Drivers

* No stored credential that can change workflow files takes part in a release.
* A release publishes exactly the files CI built and tested for the tagged commit, under the tag's version.
* No release commit lands before the tag, and nobody waits for the tip of a busy trunk: any commit CI passed can be released.
* Only a person may release 1.0.0, and GitHub enforces that, not trust. 1.0.0 is a one-time promise that the public interface is stable, and a person settles what goes with it, such as the gem's name on a registry.
* Every release before and after 1.0.0 can be made by whoever may push tags, an automated agent included.
* One workflow serves releases from trunk before 1.0.0 and from `release/X.Y` branches after it.

## Considered Options

1. The calling project's CI run for a pushed tag releases, as its last job, from the existing tag: using the run's token, it creates a release of that tag with no target commit, and publishes the files the run uploaded. A person or an agent pushes the tag, and GitHub keeps the one tag `v1.0.0` to admins, under a tag ruleset that targets exactly that tag.
2. A dispatched release workflow picks the newest commit whose CI passed, builds the release files in its run, and creates the tag and the release together by naming the target commit, with the run's token (setdef/stryker_for_ruby's design).
3. A separate workflow, `cut.yml`, pushes the tag with a GitHub App's token stored in an environment, and GitHub starts a release workflow for the tag's push (setdef/Fledge's design).
4. CI tags the commit it just built through the API with a stored token, and releases it (setdef/Lota's design).
5. GitHub starts a separate release workflow for a pushed tag, which builds and publishes (setdef/CrossLint's design).
6. A GitHub App's token for the whole release.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that meets every driver. Option 2 lost because GitHub refuses it whenever later commits changed workflow files, and because it built the release files again, in a run apart from the CI run that tested the commit. Option 3 lost because it stores a credential that can change workflow files. Option 4 lost because it stores a repository-level token that can tag. The run's token alone can't make that tag on a commit behind a trunk that changed its workflows: GitHub refuses to point a ref made with it at a commit whose workflow file differs from the default branch's, whether through the REST API or a push ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)). Option 5 lost because it rebuilds outside the CI run that tested the commit, so it publishes files that CI's tests never ran beside. Option 6 lost because it stores a credential that can change workflow files, to do more than the one thing the run's token can't. How it works is in [the release workflow's design](../design/release.md), and how it creates the release and publishes it, through a draft, is in its section [Publishing through a draft](../design/release.md#publishing-through-a-draft).

Confidence: option 1 works for a release from trunk. The release of Cutter 0.1.0, by [run 46174551629](https://github.com/setdef/Cutter/actions/runs/46174551629), the CI run for the annotated tag `v0.1.0`, ran as that run's last job once every other job had passed. With the run's token, it created a draft release of the existing tag with no target commit, uploaded the run's artifact and `SHA256SUMS`, and published the draft ([setdef/Cutter#6](https://github.com/setdef/Cutter/issues/6)). In that run, trunk's tip changed no workflow file compared with the tagged commit. Another repository's CI run released through the workflow too: setdef/stryker_for_ruby's [run 46660130119](https://github.com/setdef/stryker_for_ruby/actions/runs/46660130119), for its tag `v0.4.1`, called it at 647ae70, and its release job published the release after its gates passed. For that repository's tag `v0.5.0` on the same commit, [run 46655335480](https://github.com/setdef/stryker_for_ruby/actions/runs/46655335480) stopped its release job with `CHANGELOG.md at 4b62e9e calls for 0.4.1, not 0.5.0`, so the check that a tag's version is the one its changelog calls for stopped a tag whose version its changelog didn't call for, and GitHub has no release of `v0.5.0`. A release of an existing tag with the run's token and no target commit, made with `gh release create --verify-tag`, worked while trunk's tip had changed `ci.yml` and `fast-macos.yml`: setdef/Fledge's [run 44877043339](https://github.com/setdef/Fledge/actions/runs/44877043339) released v0.16.0 that way ([setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2)). Probe runs recorded in [setdef/Cutter#3](https://github.com/setdef/Cutter/issues/3) settled, in a public repository, that a job can read the conclusions of its in-progress run's other jobs, and that after a rerun of failed jobs `filter=latest` lists each job once, with its conclusion on the latest attempt; for a private repository, only GitHub's docs give the permission the request needs, `actions: read`. Unproven: that GitHub allows a release made through a draft while trunk's tip changes a workflow file; that GitHub refuses a push of `v1.0.0` from an account without the admin role when a tag ruleset targets exactly `v1.0.0`, since setdef/Cutter has no such ruleset yet and no push has tried one ([setdef/Cutter#43](https://github.com/setdef/Cutter/issues/43)); and a release from a `release/X.Y` branch on GitHub itself, since no release has been made from one: whether GitHub accepts the run token's push of the record commit to a release branch whose workflow files differ from the default branch's, whether `workflow_dispatch` starts CI there, what the compare endpoint answers for a cherry-picked commit, and whether GitHub allows a draft release made from a release branch's tag ([setdef/Cutter#13](https://github.com/setdef/Cutter/issues/13)). A release of a patch tag from its `release/X.Y` branch works against the stand-in for GitHub's API. [`test/exe/release_patch_test.rb`](../../../test/exe/release_patch_test.rb) runs `exe/release` for `v1.0.1` on `release/1.0` and checks that it publishes the release. [`test/exe/record_patch_test.rb`](../../../test/exe/record_patch_test.rb) runs `exe/record` and checks that it pushes a record commit to the release branch, with the `record-command`, and another to trunk, without it, and starts CI on each branch. No recorded comparison measures the options against each other on speed or cost.

### Consequences

* Good, because nothing stored can rewrite a calling project's workflows.
* Good, because the release holds the files CI tested, and no release commit comes before the tag.
* Good, because GitHub, not Cutter, keeps the release of 1.0.0 to a person, and every other release stays open to whoever may push tags.
* Bad, because each released commit runs CI twice: once on trunk, and once for its tag.
* Bad, because each calling project's CI has to build with the tag's version on a tag run, and upload the files a release publishes.
* Bad, because a person or an agent pushes each tag.
* Bad, because the record commit, pushed with the run's token, starts no workflow, so Cutter has to start CI on it with `workflow_dispatch`.
* Bad, because from 1.0.0 on, with `stable` as the default branch, GitHub runs scheduled and `workflow_run` workflows as the newest stable release has them.
* Bad, for Cutter's maintainers, because keeping the release of 1.0.0 to a person rests on GitHub's enforcement of a tag ruleset that no push of `v1.0.0` has tried yet (setdef/Cutter#43).

### Confirmation

These tests fail when the code departs from the decision:

* `test_creates_a_draft_of_the_existing_tag_with_no_target_commit`, in [`test/cutter/github/client_publish_test.rb`](../../../test/cutter/github/client_publish_test.rb), when Cutter sends a target commit with the release, or creates a release of anything but the tag.
* `test_publishes_a_draft_with_the_gem_and_its_checksums` and `test_publishes_checksums_for_the_artifacts_files`, in [`test/exe/release_test.rb`](../../../test/exe/release_test.rb), when a release publishes other files than the run's artifact and its `SHA256SUMS`.
* [`test/cutter/passed_jobs_test.rb`](../../../test/cutter/passed_jobs_test.rb), when a release goes on while another job of its run failed, was skipped or canceled, or hasn't finished.
* `test_succeeds_for_a_patch_tag_on_the_release_branch_of_its_minor_version`, in [`test/exe/release_patch_test.rb`](../../../test/exe/release_patch_test.rb), when a release of a patch tag from 1.0.0 on isn't made from the `release/X.Y` branch of its major and minor numbers.
* [`test/cutter/release_moved_tag_test.rb`](../../../test/cutter/release_moved_tag_test.rb), when a release goes on for a tag that points at another commit than the run built.
* `test_releases_1_0_0_after_a_0_x_y_release`, in [`test/cutter/release_changelog_test.rb`](../../../test/cutter/release_changelog_test.rb), when Cutter stops the tag `v1.0.0` pushed after a `0.X.Y` release, and `test_raises_the_middle_number_of_a_0_x_y_release_for_a_breaking_entry`, in [`test/cutter/versions_test.rb`](../../../test/cutter/versions_test.rb), when Cutter's version rules pick 1.0.0 after a `0.X.Y` release.

Nothing automated checks that `release.yml` takes no secret and uses only the run's token, or that a caller calls it from its last job. GitHub, not Cutter, enforces the tag ruleset.

## More Information

What the decision means for a calling project is in [Why a release is a tag on a proven commit](../../explanation/releases.md), [Tokens and permissions](../../explanation/security.md), and [The release workflow](../../reference/release.md). How a caller restricts the tag `v1.0.0` is in [Release 1.0.0](../../how-to/release-1.0.md). Revisit the decision if a push of `v1.0.0` from an account without the admin role passes a tag ruleset that targets exactly `v1.0.0` (setdef/Cutter#43), or if GitHub refuses a release made through a draft while trunk's tip changes a workflow file.
