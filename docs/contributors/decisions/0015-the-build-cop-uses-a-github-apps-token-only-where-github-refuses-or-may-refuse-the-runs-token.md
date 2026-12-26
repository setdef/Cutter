---
status: accepted
date: 2026-12-26
deciders: "The project's architect, an AI agent, set the constraints: Ruby's standard library alone mints the App's token, no secret is ever in an argument, an environment variable, or output, the App's token takes part only where GitHub refuses the run's, and nothing changes for a caller who gives no App. An AI agent chose the mechanism within them, in the work of [setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12). The architect decided in [setdef/Cutter#111](https://github.com/setdef/Cutter/issues/111) that a commit whose files GitHub may have listed only in part counts as one that changes a workflow file."
---

# The build cop uses a GitHub App's token only where GitHub refuses, or may refuse, the run's token

## Context and Problem Statement

GitHub refuses a push made with the run's token that changes a file in `.github/workflows/`, and a revert of a commit that changed one changes it back ([setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8)). It also refuses that token a branch at a commit whose workflow files differ from the default branch's ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)), so the build cop can't bisect a batch that holds such a change. A caller may give the build cop a GitHub App whose token can do both ([setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12)). Which steps does the build cop take with the App's token, and which with the run's?

## Decision Drivers

* A commit that changes a workflow file is reverted with an App and reported without one, and a batch that holds such a commit is bisected with an App (#12).
* A caller who gives no App keeps what the build cop did before.
* The App's token is used only where GitHub refuses the run's token.
* Cutter's Ruby uses only the standard library at run time ([ADR 0018](0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md)).
* A secret reaches a program from a file or standard input, never from an argument or an environment variable, and is never printed ([CONTRIBUTING.md's Security](../../../CONTRIBUTING.md#security)).

No other driver is recorded.

## Considered Options

1. Cutter's Ruby mints the App's token the first time a step needs it. The build cop uses it only to push a revert that changes or may change a workflow file, and to create the `bisect/` branches of a batch when a commit in it, or one after it on the branch, changes or may change one. Every other request and push uses the run's token.
2. The App's token for every request and push.
3. An action that mints the App's token in a step before Cutter's, as GitHub's `actions/create-github-app-token` does.

## Decision Outcome

Chosen: option 1, because a run that pushes no workflow change, and no commit that may hold one, never mints a token that can change workflows.

* Option 2 lost because every run would hold a token that can change workflows, and because GitHub would start the caller's workflows twice for each revert: once for the push, and once for the build cop's dispatch.
* Option 3 lost because it mints a token on every run, even with `revert: false`. The token would also reach Cutter through an environment variable, which CONTRIBUTING.md forbids for a secret, and would outlive the push for the rest of the job.

Taking a GitHub App, and not another credential or none, came with the requirement, and no weighing of it is recorded. How it works is in [the build cop's design](../design/build-cop.md#the-github-app).

Confidence: the deciders recorded none. Option 1 works on GitHub, on trunk. In setdef/PokaYokeMutation, [a run](https://github.com/setdef/PokaYokeMutation/actions/runs/49316721374) made a `bisect/` branch at the commit before a workflow change with the App's token. [A later run](https://github.com/setdef/PokaYokeMutation/actions/runs/49325849535) pushed [the revert of that change](https://github.com/setdef/PokaYokeMutation/commit/169e9aa26405688bb42f027a534cf56a628b3bc4) with the App's token, and deleted the bisection's branches with the run's. GitHub started [CI](https://github.com/setdef/PokaYokeMutation/actions/runs/49325950022) for that push, and [the build cop](https://github.com/setdef/PokaYokeMutation/actions/runs/49330300582) when CI ended. In setdef/RDoculous, whose caller gives an App too, [a run](https://github.com/setdef/RDoculous/actions/runs/51171149345) reverted a commit that changes no workflow file with the run's token, and minted none of the App's. Only tests against a stand-in for GitHub show the App's token used for a commit that GitHub may have listed in part. No recorded comparison measures the options against each other.

### Consequences

* Good, because a caller who gives no App stores nothing for the build cop.
* Good, because the token that can change workflows exists only in a run that needs it or may need it, and is for the caller's repository alone, with two permissions.
* Bad, for a caller who gives an App, because its key is a stored credential. Every workflow in the repository can read it, unless the caller keeps it in an environment, and anyone who obtains it can push to the repository and change its workflows for as long as the key works.
* Bad, for the people who operate a calling project, because GitHub starts the workflows that run on a push for each push made with the App's token, so a workflow that runs on a push to any branch runs on each `bisect/` branch made with it.
* Bad, for the people who operate a calling project, because a commit that GitHub may have listed in part counts as a workflow change even when it holds none. With an App, the run mints a token it may not have needed. Without one, the branch stays red until a person fixes it.
* Bad, because the build cop never revokes the App's token, which expires an hour after it is minted.
* Bad, for Cutter's maintainers, because a run can hold two tokens, each step that may take the App's exists twice in the code, and the code that signs a JSON Web Token and mints the App's token is theirs to keep.

### Confirmation

These tests fail when the code departs from the decision:

* [`test/cutter/build_cop/app_revert_take_test.rb`](../../../test/cutter/build_cop/app_revert_take_test.rb) and [`test/cutter/build_cop/bisect_app_test.rb`](../../../test/cutter/build_cop/bisect_app_test.rb), when a step takes the App's token where GitHub accepts the run's, or the run's where GitHub refuses it.
* [`test/cutter/build_cop/files_at_limit_test.rb`](../../../test/cutter/build_cop/files_at_limit_test.rb), when a commit that GitHub may have listed in part doesn't count as a workflow change.
* `test_mints_no_token_for_a_revert_that_changes_no_workflow_file`, `test_mints_no_token_without_revert`, and `test_reports_a_workflow_change_without_an_app`, in [`test/exe/build_cop_app_test.rb`](../../../test/exe/build_cop_app_test.rb), when a run mints a token it doesn't need, or a run without an App does other than report a workflow change. The Ruby these tests start can't load a gem.
* `test_asks_for_contents_and_workflows_write_on_the_repository_alone`, in [`test/cutter/github/installation_test.rb`](../../../test/cutter/github/installation_test.rb), when the App's token is for another repository or has another permission.
* `test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_out_of_its_environment`, in [`test/cutter/build_cop_workflow_test.rb`](../../../test/cutter/build_cop_workflow_test.rb), and `test_never_writes_a_token_or_the_key_in_its_output_its_summary_or_gits_command_lines`, in [`test/exe/build_cop_app_test.rb`](../../../test/exe/build_cop_app_test.rb), when a secret is where the drivers forbid it.

Nothing automated checks that GitHub accepts the App's token for these steps.

## More Information

What a caller gives the build cop is in [the build cop's reference](../../reference/build-cop.md#github-app), and what a caller risks by storing the key, in [Tokens and permissions](../../explanation/security.md#a-github-app). [ADR 0020](0020-the-ci-run-that-tested-a-commit-releases-it-with-an-apps-token-only-where-github-refuses-the-runs-token.md) holds the same rule for a release, with the same App. Revisit the decision if GitHub refuses any of these steps to the App's token, or refuses the run's token the deletion of a `bisect/` branch made with the App's.
