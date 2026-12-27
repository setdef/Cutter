---
status: accepted
date: 2026-12-27
deciders: "[setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54) records the accepted requirement that a passing CI run on trunk releases its commit, while 1.0.0 stays a person's release. [setdef/Cutter#44](https://github.com/setdef/Cutter/issues/44) records the decision that a GitHub App's token takes part only where GitHub refuses the run's token. The project's architect, an AI agent, approved the requirement of [setdef/Cutter#243](https://github.com/setdef/Cutter/issues/243) that a project without an App gets every tag and push that GitHub accepts from the run's token. The architect approved the requirements of [setdef/Cutter#259](https://github.com/setdef/Cutter/issues/259), by which a run may release a commit that it made from the one it tested. AI agents chose the rest of the mechanism and built it. No public issue records who weighed the options."
---

# The CI run that tested a commit releases what it built from it, with a GitHub App's token only where GitHub refuses the run's token

## Context and Problem Statement

A project that nobody tags piles up unreleased commits, and Cutter does such routine work without a person ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)). The token GitHub gives each run can't do all of it. GitHub refuses that token a release whose target commit changes a file under `.github/workflows/` compared with the default branch ([REST API endpoints for releases](https://docs.github.com/en/rest/releases/releases)). It also refuses it a branch or a tag at a commit with a workflow file that no branch's tip has ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15), setdef/Cutter#243). Cutter also carries fixes onto release branches, some of which it cuts at tags with such files, and from 1.0.0 on moves the branch `stable`. Which run makes the tag and the release, and with which credential?

## Decision Drivers

* Every release but 1.0.0 needs no person, unless the project chooses to tag its releases: a passing CI run releases the commit it tested, or one that Cutter made from it with nothing but the version written ([ADR 0025](0025-a-run-releases-a-commit-of-cutters-made-on-the-one-it-tested-with-nothing-but-the-version-written-unless-the-project-wants-each-tagged-commit-tested.md)), for each package of a repository of several too ([setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54), [setdef/Cutter#116](https://github.com/setdef/Cutter/issues/116)).
* No second CI run of a commit takes part in its release (setdef/Cutter#54).
* A release publishes exactly the files that run built, once every job of the run has passed.
* Nobody waits for the tip of a busy trunk.
* A stored credential that can change workflow files takes part only where GitHub refuses the run's token, and only when the caller gives one (setdef/Cutter#44).
* A project without an App gets every tag, move of `stable`, version commit, and carried fix that GitHub accepts from the run's token (setdef/Cutter#243).
* Only a person releases 1.0.0, and GitHub enforces that. From 1.0.0 on, a breaking change raises the major version, and a person settles what goes with that, such as the gem's name on a registry.
* One workflow serves releases from trunk and from `release/X.Y` branches, before 1.0.0 and after it.

## Considered Options

1. The calling project's CI run that tested a commit releases it, in a job that starts once the run's other jobs have ended, and only when they passed. A run for trunk or a release branch tags the commit it built when the changelog calls for a version, and a run for a tag that someone pushed, as for 1.0.0, releases that tag. Cutter asks for each tag and push with the run's token, and uses a GitHub App's token only once GitHub has refused one at a commit whose workflow files differ from the default branch's.
2. Only the CI run for a pushed tag releases, and a run for a branch only previews.
3. An early job of the CI run pushes the tag, and the release job releases from it.
4. A dispatched workflow picks the newest commit whose CI passed, builds its files, and creates the tag and the release together by naming the target commit, with the run's token.
5. A separate workflow pushes the tag with an App's token, and GitHub starts a release workflow for it.
6. CI tags the commit it just built through the API with a stored token, and releases it.
7. GitHub starts a separate release workflow for a pushed tag, which builds and publishes.
8. A GitHub App's token for the whole release.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that meets every driver. Cutter creates the release from the existing tag, with no target commit, so GitHub doesn't refuse it.

* Option 2 lost because each release waits for someone to push its tag, and for a second CI run of its commit.
* Option 3 lost because it uses a version up on a commit whose tests may still fail.
* Option 4 lost because GitHub refuses it once later commits change workflow files, and because it builds the files again, apart from the run that tested the commit.
* Options 5 and 6 lost because they use a stored credential for every tag, where GitHub refuses the run's token only some, and no caller could release without one.
* Option 7 lost because it publishes files that CI's tests never ran beside.
* Option 8 lost because it uses a stored credential for more than GitHub refuses the run's token, and no caller could release without an App.

How it works is in [the release workflow's design](../design/release.md), and why Cutter asks GitHub instead of working out whether it would refuse, in [The run's token first](../design/release.md#the-runs-token-first).

Confidence: option 1 works on GitHub. With the run's token, runs released [a pushed v1.0.0](https://github.com/setdef/cutter-probe/actions/runs/51808324064), [a commit of trunk, to which the run moved `stable`](https://github.com/setdef/cutter-probe/actions/runs/51863143006), [a patch from a release branch](https://github.com/setdef/cutter-probe/actions/runs/51864191508), and [five packages at once](https://github.com/setdef/Rostrum/actions/runs/50972598471). Probes in a public repository show which commits GitHub takes from the run's token (setdef/Cutter#243). Where the workflow files differed, [a run](https://github.com/setdef/RDoculous/actions/runs/49217975644) made its tag with the App's token, and [the run GitHub started for that tag](https://github.com/setdef/RDoculous/actions/runs/49221321811) found nothing left to do. Only tests against a stand-in for GitHub show Cutter turning to the App's token after a refusal, and that token moving `stable` or pushing to a release branch. What GitHub refuses the run's token in a private repository wasn't checked. No recorded comparison measures the options against each other on speed or cost.

### Consequences

* Good, because a caller who gives no App stores nothing that can rewrite its workflows, and Cutter still releases the tip of trunk and of each release branch, whatever the default branch is.
* Good, because a release made with the run's token needs no person and no second CI run, and holds the files that the run built.
* Good, because a tag ruleset on GitHub, not Cutter, keeps the release of 1.0.0 to a person.
* Bad, because someone has to push the tag of 1.0.0, each tag of a caller that sets `release-without-tag` to `false`, and each major version of a project that chooses pre-releases before it. CI then runs twice for the commit.
* Bad, for the people who operate a calling project without an App, because once a later push has changed a workflow file, the commit before it isn't released, and its changes wait for a later commit. For the same reason, a release branch can't be cut at a tag with a workflow file that no branch's tip has any more, and the fixes for it wait until a person cuts it.
* Bad, for a caller who gives an App, because its key is a stored credential that can push to the repository and change its workflows for as long as the key works. A tag made with the App's token also starts a second CI run that releases nothing.
* Bad, because each calling project's CI has to build what a job of Cutter's gives it: a commit that states the version, or the version alone. Cutter can't tell when a build ignores either.
* Bad, for Cutter's maintainers, because each step of the release can hold two tokens and has a path for GitHub's refusal, and because GitHub doesn't start a workflow for a push made with the run's token, so Cutter has to start CI there.

### Confirmation

These tests fail when the code departs from the decision:

* [`test/cutter/release_command_untagged_test.rb`](../../../test/cutter/release_command_untagged_test.rb) and [`test/cutter/release_command_untagged_hold_test.rb`](../../../test/cutter/release_command_untagged_hold_test.rb), when a run for a branch doesn't tag the commit it built, or tags it while another job failed.
* `test_creates_a_draft_of_the_existing_tag_with_no_target_commit`, in [`test/cutter/github/client_publish_test.rb`](../../../test/cutter/github/client_publish_test.rb), when Cutter sends a target commit with a release.
* [`test/cutter/release_command_untagged_app_test.rb`](../../../test/cutter/release_command_untagged_app_test.rb), [`test/cutter/version_commit_app_test.rb`](../../../test/cutter/version_commit_app_test.rb), [`test/cutter/stable_move_app_test.rb`](../../../test/cutter/stable_move_app_test.rb), and [`test/cutter/carrier_push_test.rb`](../../../test/cutter/carrier_push_test.rb), when a step that GitHub refused the run's token goes ahead without an App, or doesn't take the App's token with one.
* [`test/cutter/release_command_untagged_elsewhere_test.rb`](../../../test/cutter/release_command_untagged_elsewhere_test.rb), [`test/cutter/version_commit_run_token_test.rb`](../../../test/cutter/version_commit_run_token_test.rb), [`test/cutter/carrier_run_token_test.rb`](../../../test/cutter/carrier_run_token_test.rb), and [`test/cutter/run_token_try_test.rb`](../../../test/cutter/run_token_try_test.rb), when a step takes the App's token, or holds back for want of an App, where GitHub accepts the run's, or takes the App's token past a refusal for another cause.
* [`test/cutter/versions_test.rb`](../../../test/cutter/versions_test.rb), when Cutter's version rules pick 1.0.0.

GitHub refused an account without the admin role a tag that such a ruleset covers ([setdef/Cutter#43](https://github.com/setdef/Cutter/issues/43)). Nothing automated checks that a caller's build uses the commit or the version it was given.

## More Information

What the decision means for a calling project is in [Why a release is a tag on a proven commit](../../explanation/releases.md), and what a caller risks by storing an App's key, in [Tokens and permissions](../../explanation/security.md#a-github-app). Revisit the decision if GitHub refuses the App's token a tag, a move of `stable`, or a push that it refuses the run's token.
