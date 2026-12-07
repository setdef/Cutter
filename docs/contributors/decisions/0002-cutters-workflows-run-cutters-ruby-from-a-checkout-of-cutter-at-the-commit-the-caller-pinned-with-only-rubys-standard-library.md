---
status: accepted
date: 2026-11-27
deciders: "The project's architect, an AI agent, chose the mechanism. The maintainer agreed that Cutter's code doesn't ship as a gem. No public issue records the decision; [Pinning Cutter](../../reference/README.md#pinning-cutter) describes its outcome."
---

# Cutter's workflows run Cutter's Ruby from a checkout of Cutter at the commit the caller pinned, with only Ruby's standard library

## Context and Problem Statement

Cutter's workflows need code: changelog parsing, version rules, and calls to GitHub's API. A reusable workflow's jobs run in the calling project's run, where `actions/checkout` fetches the caller's repository unless told otherwise, and the caller pins Cutter's workflow at a commit in its `uses:` line. How does Cutter's code reach a calling project's run, and at which version?

## Decision Drivers

* One pin in the caller's workflow fixes both the workflow and the code it runs.
* Nothing Cutter needs loads into, or resolves against, the caller's bundle.
* Cutter is published nowhere outside GitHub.

## Considered Options

1. The reusable workflow checks out Cutter at `job.workflow_sha`, from `job.workflow_repository`, as GitHub's contexts docs show for a called workflow that checks out its source, and runs its Ruby with only the standard library, on the Ruby the workflow installs (4.0).
2. A gem the workflow installs.
3. Shell scripts in the workflow files.
4. A Ruby library vendored into each calling repository.

## Decision Outcome

Chosen: option 1, because one pin fixes both the workflow and its Ruby, nothing joins the caller's bundle, and nothing is published outside GitHub. Option 2 lost because it adds a second version to keep in step with the workflow's pin, every fix needs a release of the gem as well, and publishing to RubyGems isn't part of Cutter. Option 3 lost because the logic (changelog parsing, version rules, bisection) is too large to test and type-check well in shell, and the project's gates are for Ruby. Option 4 lost because the copies drift apart, which is the problem Cutter exists to end ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)). What a caller pins, and why, is in [Pinning Cutter](../../reference/README.md#pinning-cutter) and in [Tokens and permissions](../../explanation/security.md#pinning-cutter). How it works is in [the release workflow's design](../design/release.md).

Confidence: GitHub's [contexts docs](https://docs.github.com/en/actions/reference/workflows-and-actions/contexts) document `job.workflow_sha` and `job.workflow_repository`, and give an example of a reusable workflow that checks out its source with them. The release of Cutter 0.1.0, by [run 46174551629](https://github.com/setdef/Cutter/actions/runs/46174551629), checked Cutter out through both contexts at the commit the run was for, 647ae70, in a local call (`uses: ./.github/workflows/release.yml`), and ran its release and record steps on Ruby 4.0.9 with only the standard library ([setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2)). Another repository's workflow called Cutter's at a pinned commit in setdef/stryker_for_ruby's [run 46660130119](https://github.com/setdef/stryker_for_ruby/actions/runs/46660130119), the release run for its tag `v0.4.1`, which calls `release.yml` at 647ae70. In that run, the checkout step that takes its repository from `job.workflow_repository` and its ref from `job.workflow_sha` got setdef/Cutter and 647ae70. The run then ran Cutter's release step and record step on Ruby 4.0.9 and published the release. setdef/stryker_for_ruby's [build cop](https://github.com/setdef/stryker_for_ruby/blob/trunk/.github/workflows/build-cop.yml) runs Ruby with only the standard library on a GitHub-hosted runner, on the runner's preinstalled Ruby. No recorded comparison with option 2 exists.

### Consequences

* Good, because one pin fixes the workflow and its code, no package registry takes part, and nothing joins the caller's bundle.
* Bad, for Cutter's maintainers, because Cutter's Ruby can use no gem at run time, so they write and test what a gem would give it, such as an HTTP client with retries.
* Bad, because each run checks out a second repository.
* Bad, because GitHub Enterprise Server lacks `job.workflow_sha`, so Cutter runs only on github.com.

### Confirmation

The tests in `test/exe/` run `exe/release`, `exe/record`, and `exe/rubygems` in a child Ruby process ([`test/support/release_run.rb`](../../../test/support/release_run.rb), [`test/support/record_run.rb`](../../../test/support/record_run.rb), and [`test/support/rubygems_run.rb`](../../../test/support/rubygems_run.rb)). [`test/support/child_ruby.rb`](../../../test/support/child_ruby.rb) starts it with `--disable-gems` and Bundler's variables cleared, so the child loads Ruby's standard library and no installed gem, wherever the gems are installed. The tests fail when a script requires a gem. `test/child_ruby_test.rb` checks that the child can't load a gem from Ruby's default gem folder, or from a folder that `GEM_HOME` names. Nothing automated checks that `release.yml` checks Cutter out at `job.workflow_sha` from `job.workflow_repository`.

## More Information

Revisit the decision if Cutter comes to support GitHub Enterprise Server.
