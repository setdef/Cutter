---
status: proposed
date: 2026-11-27
deciders: "The project's architect, an AI agent, chose the mechanism. The maintainer set its constraints: no way around the refusal in [setdef/stryker_for_ruby#109](https://github.com/setdef/stryker_for_ruby/issues/109), and a release of 1.0.0 or later that only a person can make, which he accepted as a pushed tag that GitHub can restrict. The first slice of the work is [setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2)."
---

# A release runs as the last job of the calling project's CI run for a tag, from that existing tag, with the run's token

## Context and Problem Statement

Each of setdef's repositories released differently, by accident, and one way failed. setdef/stryker_for_ruby's release workflow named a target commit when it created the GitHub release. GitHub refuses that request from a run's `GITHUB_TOKEN` when the target commit changes a file under `.github/workflows/` compared with the default branch, so GitHub refused the release of any commit behind a trunk that had changed its workflows ([setdef/stryker_for_ruby#109](https://github.com/setdef/stryker_for_ruby/issues/109), which quotes GitHub's REST docs). Which workflow makes the tag and the release, with which credential, and what does the release publish?

## Decision Drivers

* No stored credential that can change workflow files takes part in a release.
* A release publishes exactly the files CI built and tested for the tagged commit, under the tag's version.
* No release commit lands before the tag, and nobody waits for the tip of a busy trunk: any commit CI passed can be released.
* From 1.0.0 on, only a person may release, and GitHub enforces that, not trust.
* One workflow serves releases from trunk before 1.0.0 and from `release/X.Y` branches after it.

## Considered Options

1. The calling project's CI run for a pushed tag releases, as its last job, from the existing tag, with `gh release create --verify-tag` and no target commit, using the run's token. A person or an agent pushes the tag, and a tag ruleset limits tags from `v1.0.0` on to admins.
2. A dispatched release workflow picks the newest commit whose CI passed, builds the release files in its run, and creates the tag and the release together by naming the target commit, with the run's token (setdef/stryker_for_ruby's design).
3. A separate workflow, `cut.yml`, pushes the tag with a GitHub App's token stored in an environment, and GitHub starts a release workflow for the tag's push (setdef/Fledge's design).
4. CI tags the commit it just built through the API with a stored token, and releases it (setdef/Lota's design).
5. GitHub starts a separate release workflow for a pushed tag, which builds and publishes (setdef/CrossLint's design).
6. A GitHub App's token for the whole release.

## Decision Outcome

Chosen: option 1, because it is the one option weighed that meets every driver. Option 2 lost because GitHub refuses it whenever later commits changed workflow files, and because it built the release files again, in a run apart from the CI run that tested the commit. Option 3 lost because it stores a credential that can change workflow files. Option 4 lost because it stores a repository-level token that can tag. Whether the run's token alone could make that tag, on a commit behind a trunk that changed its workflows, is unproven ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)). Option 5 lost because it rebuilds outside the CI run that tested the commit, so it publishes files that CI's tests never ran beside. Option 6 lost because it stores a credential that can change workflow files, to do more than the one thing the run's token can't. How it works is in [Why a release is a tag on a proven commit](../../explanation/releases.md), [Tokens and permissions](../../explanation/security.md), and [The release workflow](../../reference/release.md).

Confidence: a release from an existing tag, with the run's token and no target commit, works when trunk's tip changes workflow files. setdef/Fledge's [run 44877043339](https://github.com/setdef/Fledge/actions/runs/44877043339) released v0.16.0 that way while trunk's tip had changed `ci.yml` and `fast-macos.yml` ([setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2) records it too). Two facts the design rests on are unproven: whether a job can read the conclusions of its in-progress run's other jobs ([setdef/Cutter#3](https://github.com/setdef/Cutter/issues/3)), and whether the ruleset pattern `v[1-9]*` matches as GitHub's fnmatch rules predict ([setdef/Cutter#16](https://github.com/setdef/Cutter/issues/16)). No recorded comparison measures the options against each other on speed or cost.

### Consequences

* Good, because nothing stored can rewrite a calling project's workflows.
* Good, because the release holds the files CI tested, and no release commit comes before the tag.
* Good, because GitHub, not Cutter, keeps releases from 1.0.0 on to a person.
* Bad, because each released commit runs CI twice: once on trunk, and once for its tag.
* Bad, because each calling project's CI has to build with the tag's version on a tag run, and upload the files a release publishes.
* Bad, because a person or an agent pushes each tag.
* Bad, because the record commit, pushed with the run's token, starts no workflow, so Cutter has to start CI on it with `workflow_dispatch`.
* Bad, because from 1.0.0 on, with `stable` as the default branch, GitHub runs scheduled and `workflow_run` workflows as the newest stable release has them.
* Bad, for Cutter's maintainers, because the release's checks rest on GitHub behaviors that setdef/Cutter#3 and #16 still have to prove.

### Confirmation

Nothing checks it yet. The tests that close [setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2) and [setdef/Cutter#4](https://github.com/setdef/Cutter/issues/4) will.

## More Information

How a caller restricts tags from `v1.0.0` on is in [Release 1.0.0](../../how-to/release-1.0.md). Revisit the decision if setdef/Cutter#3 or #16 finds that GitHub behaves otherwise than this design expects.
