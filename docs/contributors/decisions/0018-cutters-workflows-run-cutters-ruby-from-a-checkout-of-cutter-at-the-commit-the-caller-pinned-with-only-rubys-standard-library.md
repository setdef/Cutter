---
status: accepted
date: 2026-12-26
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

1. The reusable workflow checks out Cutter at `job.workflow_sha`, from `job.workflow_repository`, and runs its Ruby with only the standard library.
2. A gem the workflow installs.
3. Shell scripts in the workflow files.
4. A Ruby library vendored into each calling repository.

## Decision Outcome

Chosen: option 1, because one pin fixes both the workflow and its Ruby, nothing joins the caller's bundle, and nothing is published outside GitHub. Option 2 lost because it adds a second version to keep in step with the workflow's pin, every fix needs a release of the gem as well, and publishing to RubyGems isn't part of Cutter. Option 3 lost because the logic (changelog parsing, version rules, bisection) is too large to test and type-check well in shell, and the project's gates are for Ruby. Option 4 lost because the copies drift apart, which is the problem Cutter exists to end ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)).

How a job gets the Ruby it runs Cutter on is in [the release workflow's design](../design/release.md#the-ruby-a-job-runs-cutter-on).

Confidence: option 1 works from another repository. In [a run of setdef/cutter-probe](https://github.com/setdef/cutter-probe/actions/runs/51863143006), whose workflow pins Cutter at 2018733e, the release job checked out setdef/Cutter at that commit, and its Ruby released v1.2.0. GitHub's [contexts docs](https://docs.github.com/en/actions/reference/workflows-and-actions/contexts) document both contexts, with an example of a reusable workflow that checks out its source. No recorded comparison with option 2 exists.

### Consequences

* Good, because one pin fixes the workflow and its code, no package registry takes part, and nothing joins the caller's bundle.
* Bad, for Cutter's maintainers, because Cutter's Ruby can use no gem at run time, so they write and test what a gem would give it, such as a client for GitHub's API.
* Bad, because each run checks out a second repository.
* Bad, because GitHub Enterprise Server lacks `job.workflow_sha`, so Cutter runs only on github.com.

### Confirmation

The tests in `test/exe/` run Cutter's Ruby scripts through [`test/support/child_ruby.rb`](../../../test/support/child_ruby.rb), which starts a Ruby that can load the standard library and no installed gem, so they fail when a script requires a gem. [`test/child_ruby_test.rb`](../../../test/child_ruby_test.rb) checks that the child can't load one. Nothing automated checks that the workflows check Cutter out at `job.workflow_sha` from `job.workflow_repository`.

## More Information

What a caller pins, and why, is in [Pinning Cutter](../../reference/README.md#pinning-cutter) and in [Tokens and permissions](../../explanation/security.md#pinning-cutter). Revisit the decision if Cutter comes to support GitHub Enterprise Server.
