---
status: accepted
date: 2026-12-02
deciders: "The project's architect, an AI agent, set the constraints: the App's token is minted with Ruby's standard library alone, the key and the token are never in an argument, an environment variable, or output, the App's token is used only where GitHub refuses the run's token, and a caller who gives no App keeps what the build cop did before. An AI agent chose the mechanism within those constraints, in the work of [setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12). The requirement, that a caller may give the build cop a GitHub App, has been in [the build cop's reference](../../reference/build-cop.md#github-app) since Cutter's user documentation was first written, with #12."
---

# The build cop uses a GitHub App's token only where GitHub refuses the run's token

## Context and Problem Statement

GitHub refuses a push made with the run's token that changes a file in `.github/workflows/`, and a revert of a commit that changed one changes it back ([setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8)). GitHub also refuses a reference made with the run's token at a commit whose workflow files differ from the default branch's ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)), so a batch that holds such a change can't be bisected on `bisect/` branches made with that token ([setdef/Cutter#11](https://github.com/setdef/Cutter/issues/11)). With the run's token alone, the build cop reports such a commit or batch, and the branch stays red until a person fixes it. The requirement in #12 is that a caller may give the build cop a GitHub App, with the `app-id` input and the `app-private-key` secret, so that the build cop reverts such a commit and bisects such a batch. The App's private key is a stored credential: anyone who obtains it can push to the caller's repository and change its workflows, and a job that calls a reusable workflow can't name an environment, so the key is a repository or organization secret that every workflow in the repository can read ([Tokens and permissions](../../explanation/security.md#a-github-app-for-the-build-cop)). When a caller gives the build cop an App, which of its steps does it take with the App's token, and which with the run's?

## Decision Drivers

* A commit that changes a workflow file is reverted with an App and reported without one, and a batch that holds such a commit is bisected with an App (#12).
* A caller who gives no App keeps what the build cop did before.
* The App's token is used only where GitHub refuses the run's token.
* Cutter's Ruby uses only the standard library at run time ([ADR 0002](0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md)).
* A secret reaches a program from a file or standard input, never from an argument or an environment variable, and is never printed ([CONTRIBUTING.md's Security](../../../CONTRIBUTING.md#security)).

No other driver is recorded.

## Considered Options

1. Cutter's Ruby mints the App's token with `OpenSSL`, the first time a push needs it, for the caller's repository alone with Contents and Workflows write, and uses it only to push a revert that changes a workflow file and to create the `bisect/` branches of a batch in which a commit, or one after it on the branch, changes a workflow file. The build cop makes every other request and push with the run's token, among them the deletion of those `bisect/` branches and the start of CI on them. The key reaches Cutter's Ruby on standard input, after the run's token.
2. The App's token for every request and push.
3. An action that mints the App's token in a step before Cutter's, as GitHub's `actions/create-github-app-token` does.

## Decision Outcome

Chosen: option 1, because a run that pushes no workflow change never mints a token that can change workflows, and with `revert: false` no run mints one. Option 2 lost because every run would hold a token that can change workflows, and GitHub would start the caller's workflows twice for every revert pushed with it: once for the push, and once for the build cop's dispatch. Option 3 lost because it mints a token on every run, with or without a workflow change and with `revert: false`; the token would reach Cutter's step through the job's expressions and an environment variable, which CONTRIBUTING.md forbids for a secret; and the token would outlive the push for the rest of the job. The build cop creates every `bisect/` branch of a batch that holds a workflow change with the App's token, and not only those whose workflow files differ, because telling which trials need it would take the files of the commits that a batch sets aside as reverted pairs too, and one minted token serves the whole run. Whether to take a GitHub App at all, rather than another credential or none, came with the requirement, and no weighing of it is recorded. How it works is in [the build cop's design](../design/build-cop.md#the-github-app).

Confidence: not recorded by the deciders. The evidence shows that option 1 works against a fake of GitHub's answers, the stand-in for GitHub's API, and bare git repositories: the build cop pushes a workflow change's revert with the App's token and every other revert with the run's, creates a batch's `bisect/` branches with the App's token only when a commit of the batch, or one after it, changes a workflow file, and mints no token in a run that needs none. The build cop has never run against a real App on a real repository, so these rest on GitHub alone, as [the design's Traps](../design/build-cop.md#traps) list them: that GitHub mints a token for the App's JSON Web Token as its docs say, with the two permissions asked for, and that a token with no `metadata` permission still pushes; that a push with that token of a revert that changes a workflow file passes GitHub's check of workflow files; that GitHub starts the caller's workflows for that push and sends `workflow_run` when they end; that GitHub lets the build cop create, with the App's token, a `bisect/` branch whose workflow files differ from the default branch's, and delete it with the run's; and that GitHub hands a secret of several lines to the step's environment, and `printf` to Ruby, with its line breaks. No recorded comparison measures the options against each other.

### Consequences

* Good, because a caller who gives no App stores nothing for the build cop, and the build cop reports a workflow change as it did before.
* Good, because with an App, a run mints a token that can change workflows only when it pushes a workflow change's revert or bisects a batch that holds one, and that token reaches the caller's repository alone, with two permissions.
* Bad, for a caller who gives an App, because its key is a stored credential that every workflow in the repository can read, and anyone who obtains it can push to the repository and change its workflows for as long as the key works.
* Bad, for the people who operate a calling project, because GitHub starts the workflows that run on a push for each push made with the App's token, so a workflow that runs on a push to any branch runs on each `bisect/` branch that the build cop creates with the App's token.
* Bad, because the build cop never revokes the App's token, which expires an hour after it is minted, though the process that holds it ends with the step.
* Bad, for Cutter's maintainers, because a run holds two tokens, each step taken with the App's token has a second method in the hands or the port, as the revert has `revert_with_app` and a `bisect/` branch `create_branch_with_app`, and the maintainers keep Cutter's code that signs a JSON Web Token and mints an installation's token.

### Confirmation

These tests fail when the code departs from the decision:

* `test_pushes_the_revert_with_the_apps_token_and_starts_no_ci` and `test_pushes_with_the_runs_token_a_commit_that_changes_no_workflow_file`, in [`test/cutter/build_cop/app_revert_take_test.rb`](../../../test/cutter/build_cop/app_revert_take_test.rb), when a revert that changes a workflow file isn't pushed with the App's token, or a revert that changes none is, while the caller gave an App.
* `test_pushes_the_branch_with_the_apps_token_and_starts_ci_with_the_runs`, `test_pushes_the_branch_with_the_runs_token_for_a_batch_with_no_workflow_change`, and `test_deletes_the_branches_with_the_runs_token_once_it_finds_the_commit`, in [`test/cutter/build_cop/bisect_app_test.rb`](../../../test/cutter/build_cop/bisect_app_test.rb), when the build cop creates a `bisect/` branch of a batch that holds a workflow change with any token but the App's, or one of a batch with none with the App's, or deletes the branches with any token but the run's.
* `test_mints_no_token_for_a_revert_that_changes_no_workflow_file` and `test_mints_no_token_without_revert`, in [`test/exe/build_cop_app_test.rb`](../../../test/exe/build_cop_app_test.rb), when `exe/build-cop` mints the App's token in a run that pushes no workflow change, or with `revert: false`. `test_mints_nothing_until_it_is_needed`, in [`test/cutter/github/app_token_test.rb`](../../../test/cutter/github/app_token_test.rb), fails when making the App's token asks GitHub for anything before git needs it.
* `test_reports_a_commit_that_changes_a_workflow_file`, in [`test/cutter/build_cop/unrevertable_change_test.rb`](../../../test/cutter/build_cop/unrevertable_change_test.rb), `test_reports_a_batch_with_a_commit_that_changes_a_workflow_file`, in [`test/cutter/build_cop/bisect_report_test.rb`](../../../test/cutter/build_cop/bisect_report_test.rb), and `test_reports_a_workflow_change_without_an_app`, in [`test/exe/build_cop_app_test.rb`](../../../test/exe/build_cop_app_test.rb), when a run without an App does other than report a workflow change.
* `test_asks_for_contents_and_workflows_write_on_the_repository_alone`, in [`test/cutter/github/installation_test.rb`](../../../test/cutter/github/installation_test.rb), when the request for the token asks for another repository or another permission.
* `test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_out_of_its_environment`, in [`test/cutter/build_cop_workflow_test.rb`](../../../test/cutter/build_cop_workflow_test.rb), when the workflow's step hands the key to Ruby any other way, or leaves it in Ruby's environment.
* `test_never_writes_a_token_or_the_key_in_its_output_its_summary_or_gits_command_lines`, in [`test/exe/build_cop_app_test.rb`](../../../test/exe/build_cop_app_test.rb), when a run writes the run's token, the App's token, or a line of the key in its output, its summary, or a command line of git's.

The tests in `test/exe/` run `exe/build-cop` in a child Ruby that loads no gem, as [ADR 0002](0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) says, so they fail when minting needs a gem. Nothing automated checks that GitHub accepts the App's token for any of these steps.

## More Information

What a caller gives the build cop, and what a caller risks by storing the key, are in [the build cop's reference](../../reference/build-cop.md#github-app) and in [Tokens and permissions](../../explanation/security.md#a-github-app-for-the-build-cop). Under [ADR 0003](0003-a-release-runs-as-the-last-job-of-the-calling-projects-ci-run-for-a-tag-from-that-existing-tag-with-the-runs-token.md), no stored credential that can change workflow files takes part in a release; this record states the build cop's choice. Revisit the decision if a real run finds that GitHub refuses any of these steps to the App's token, or refuses the run's token the deletion of a `bisect/` branch that the build cop made with the App's token.
