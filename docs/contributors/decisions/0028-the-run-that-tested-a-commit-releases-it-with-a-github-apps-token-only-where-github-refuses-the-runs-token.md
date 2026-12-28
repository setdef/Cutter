---
status: accepted
date: 2026-12-27
deciders: "[setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54) records the accepted requirement that a passing run releases its commit, while 1.0.0 stays a person's release. [setdef/Cutter#44](https://github.com/setdef/Cutter/issues/44) records the decision that a GitHub App's token takes part only where GitHub refuses the run's token. The project's architect, an AI agent, approved the requirement of [setdef/Cutter#243](https://github.com/setdef/Cutter/issues/243) that a project without an App gets every tag and push that GitHub accepts from the run's token. The maintainer decided which commit a release tags, in [ADR 0027](0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md). AI agents chose the rest of the mechanism and built it. No public issue records who weighed the options."
---

# The run that tested a commit releases it, with a GitHub App's token only where GitHub refuses the run's token

## Context and Problem Statement

A project that nobody tags piles up unreleased commits, and Cutter does such routine work without a person ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)). Cutter commits each version to the branch before the tests, and tags that commit once they pass ([ADR 0027](0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md)). The token GitHub gives each run can't do all of it. GitHub refuses that token a release whose target commit changes a file under `.github/workflows/` compared with the default branch ([REST API endpoints for releases](https://docs.github.com/en/rest/releases/releases)). It also refuses it a branch or a tag at a commit with a workflow file that no branch's tip has ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15), setdef/Cutter#243). Cutter also takes fixes to release branches, some of which it cuts at tags with such files, and from 1.0.0 on moves the branch `stable`. Which run makes the tag and the release, and with which credential?

## Decision Drivers

* No release but 1.0.0 waits for a person, for each package of a repository of several too ([setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54), [setdef/Cutter#116](https://github.com/setdef/Cutter/issues/116)).
* No second run of a commit takes part in its release (setdef/Cutter#54).
* A release publishes exactly the files that run built, once every job of the run has passed.
* Nobody waits for the tip of a busy trunk.
* A stored credential that can change workflow files takes part only where GitHub refuses the run's token, and only when the caller gives one (setdef/Cutter#44).
* A project without an App gets every tag, move of `stable`, and backported fix that GitHub accepts from the run's token (setdef/Cutter#243).
* Only a person releases 1.0.0, and GitHub enforces that.
* One workflow serves releases from trunk and from release branches, before 1.0.0 and after it.

## Considered Options

1. The calling project's run that tested Cutter's commit releases it, in a job that starts once the run's other jobs have ended, and only when they passed. A run for the tag of 1.0.0, which a person pushes, releases that tag. Cutter asks for each tag and push with the run's token, and uses a GitHub App's token only once GitHub has refused one at a commit whose workflow files differ from the default branch's.
2. Only the run for a pushed tag releases, and a run for a branch only previews.
3. An early job of the run pushes the tag, and the release job releases from it.
4. A dispatched workflow picks the newest commit whose run passed, builds its files, and creates the tag and the release together by naming the target commit, with the run's token.
5. A separate workflow pushes the tag with an App's token, and GitHub starts a release workflow for it.
6. The run tags the commit it just built through the API with a stored token, and releases it.
7. GitHub starts a separate release workflow for a pushed tag, which builds and publishes.
8. A GitHub App's token for the whole release.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that meets every driver. Cutter creates the release from the existing tag, with no target commit, so GitHub doesn't refuse it.

* Option 2 lost because each release waits for someone to push its tag, and for a second run of its commit.
* Option 3 lost because it uses a version up on a commit whose tests may still fail.
* Option 4 lost because GitHub refuses it once later commits change workflow files, and because it builds the files again, apart from the run that tested the commit.
* Options 5 and 6 lost because they use a stored credential for every tag, where GitHub refuses the run's token only some, and no caller could release without one.
* Option 7 lost because it publishes files that the tests never ran beside.
* Option 8 lost because it uses a stored credential for more than GitHub refuses the run's token, and no caller could release without an App.

How it works is in [the release workflow's design](../design/release.md), and why Cutter asks GitHub instead of working out whether it would refuse, in [The run's token first](../design/release.md#the-runs-token-first).

Confidence: option 1 works on GitHub. With the run's token, runs released [a pushed v1.0.0](https://github.com/setdef/cutter-probe/actions/runs/51808324064), [a commit of trunk, to which the run moved `stable`](https://github.com/setdef/cutter-probe/actions/runs/51863143006), [a patch from a release branch](https://github.com/setdef/cutter-probe/actions/runs/51864191508), and [five packages at once](https://github.com/setdef/Rostrum/actions/runs/50972598471). Probes in a public repository show which commits GitHub takes from the run's token (setdef/Cutter#243). Where the workflow files differed, [a run](https://github.com/setdef/RDoculous/actions/runs/49217975644) made its tag with the App's token. Only tests against a stand-in for GitHub show Cutter turning to the App's token after a refusal, and that token moving `stable` or pushing to a release branch. What GitHub refuses the run's token in a private repository wasn't checked. No recorded comparison measures the options against each other on speed or cost.

### Consequences

* Good, because a caller who doesn't give an App stores nothing that can rewrite its workflows, and Cutter still releases from trunk and from each release branch, whatever the default branch is.
* Good, because a release waits for neither a person nor a second run, and holds the files that the run built.
* Good, because a tag ruleset on GitHub, not Cutter, keeps the release of 1.0.0 to a person.
* Bad, because someone has to push the tag of 1.0.0, and its commit is tested twice.
* Bad, for the people who operate a calling project without an App, because GitHub refuses the tag when somebody pushes a change to a workflow file while the release is being tested, and because a release branch can't be cut at a tag with a workflow file that no branch's tip has any more. A person then makes the tag or the branch.
* Bad, for a caller who gives an App, because its key is a stored credential that can push to the repository and change its workflows for as long as the key works. A tag made with the App's token also starts a second run, which releases nothing, in a project whose workflow runs on that tag.
* Bad, because each job of a calling project has to check out the commit it is given. A job that ignores it tests or builds another one, and only `cutter lint` can tell.
* Bad, for Cutter's maintainers, because each step of the release can hold two tokens and has a path for GitHub's refusal, and because GitHub doesn't start a workflow for a push made with the run's token, so Cutter has to start one there.

### Confirmation

These tests fail when the code departs from the decision:

* `test_tags_the_commit_that_prepare_made_and_publishes_its_release` and `test_releases_nothing_when_another_job_failed`, in [`test/cutter/release_command_test.rb`](../../../test/cutter/release_command_test.rb), when a run doesn't release the commit it tested, or releases it while another job failed.
* `test_releases_the_1_0_0_that_a_person_tagged` and `test_leaves_any_other_tag_alone`, in [`test/cutter/release_command_tag_test.rb`](../../../test/cutter/release_command_tag_test.rb), when a run for a tag releases anything but a person's 1.0.0.
* `test_creates_a_draft_of_the_existing_tag_with_no_target_commit`, in [`test/cutter/github/client_publish_test.rb`](../../../test/cutter/github/client_publish_test.rb), when Cutter sends a target commit with a release.
* `test_tags_with_the_apps_token_what_github_refuses_the_runs` and `test_files_an_issue_when_github_refuses_the_tag_and_there_is_no_app`, in [`test/cutter/release_command_trouble_test.rb`](../../../test/cutter/release_command_trouble_test.rb), [`test/cutter/stable_move_app_test.rb`](../../../test/cutter/stable_move_app_test.rb), and [`test/cutter/carrier_push_test.rb`](../../../test/cutter/carrier_push_test.rb), when a step that GitHub refused the run's token goes ahead without an App, or doesn't take the App's token with one.
* [`test/cutter/carrier_run_token_test.rb`](../../../test/cutter/carrier_run_token_test.rb) and [`test/cutter/run_token_try_test.rb`](../../../test/cutter/run_token_try_test.rb), when a step takes the App's token where GitHub accepts the run's, or past a refusal for another cause.
* [`test/cutter/versions_test.rb`](../../../test/cutter/versions_test.rb), when Cutter's version rules pick 1.0.0.

GitHub refused an account without the admin role a tag that such a ruleset covers ([setdef/Cutter#43](https://github.com/setdef/Cutter/issues/43)). `cutter lint` finds a job that doesn't check out the commit it is given, and nothing automated checks a project that doesn't run it.

## More Information

What the decision means for a calling project is in [Why Cutter releases the way it does](../../explanation/releases.md), and what a caller risks by storing an App's key, in [Tokens and permissions](../../explanation/security.md#a-github-app). [ADR 0022](0022-the-build-cop-uses-a-github-apps-token-only-once-github-has-refused-the-runs-token.md) holds the same rule for the build cop. Revisit the decision if GitHub refuses the App's token a tag, a move of `stable`, or a push that it refuses the run's token.
