# Tokens and permissions

Cutter's workflows push commits, create releases from tags, move branches, and revert commits in your repository. This page explains which credentials they use to do it, what each one can reach, and what you give up when you add one. Each workflow's [reference](../reference/README.md) lists the exact permissions it needs.

## The run's token

Every GitHub Actions job gets a token, `GITHUB_TOKEN`, that GitHub creates for it and that expires when the job finishes. Its rights are the ones your workflow grants it in `permissions:`, limited to your repository. A workflow that calls one of Cutter's can only pass on those rights, or fewer: GitHub doesn't let a called workflow raise them.

Cutter's release workflow uses this token and nothing else, and so does the build cop unless you give it a GitHub App. Not in v0.1.3 or earlier: [setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12). Nothing about them is stored where someone could steal it later.

The token has limits that shape what Cutter does:

- **A push made with it starts no workflow,** apart from `workflow_dispatch`. After Cutter pushes a record commit or a revert, it starts your CI workflow by hand, and no `workflow_run` event comes when it ends, so the build cop learns the result from its schedule. Not in v0.1.3 or earlier: [setdef/Cutter#48](https://github.com/setdef/Cutter/issues/48). With `watch: true`, it learns the result from its `watch` job instead.
- **It can't create or change a workflow file.** GitHub refuses a push made with it that adds or changes a file under `.github/workflows/`. The build cop therefore can't revert a commit that changed one, or bisect past it, and leaves those to you. Not in v0.1.3 or earlier: [setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12). With a GitHub App, it does both, with the App's token.
- **It can't create a release whose target commit changes a workflow file** compared with your default branch. Cutter creates each release from the tag you pushed, and passes no target commit, which GitHub allows.

## The permissions you grant

| Permission | Release workflow | Build cop |
| - | - | - |
| `contents: write` | creates the release, uploads its files, pushes the record commit. Not in v0.1.3 or earlier: [setdef/Cutter#14](https://github.com/setdef/Cutter/issues/14). From 1.0.0 on, it also moves `stable` | pushes reverts and `bisect/` branches |
| `actions: write` | reads the run's jobs, downloads its artifact, starts your CI | reads CI runs, runs failed jobs again, starts your CI |

Grant them on the job that calls Cutter, and keep `permissions:` empty, or read-only, at the top of the workflow, so your other jobs get none of them.

## A GitHub App, for the build cop

Not in v0.1.3 or earlier: [setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12).

The build cop can take a [GitHub App](../reference/build-cop.md#github-app) whose token may change workflow files. With it, the build cop reverts and bisects past workflow changes too.

The App's private key is a stored credential. Anyone who obtains it can push to your repository and change its workflows, for as long as the key works. A job that calls a reusable workflow can't name an environment, so the key has to be a repository or organization secret, which every workflow in the repository can read. Add the App only if reverting workflow changes by hand costs you more than that risk.

Within the build cop's job, Cutter keeps the key and the token it mints from the key out of sight:

- The key reaches Cutter's Ruby on standard input, after the run's token. It is never an argument, which other users of the runner could read in its process list, and never in an environment variable that a process Cutter starts would inherit.
- Cutter mints a token from the App only when it pushes a revert that changes a workflow file, or creates a `bisect/` branch for a batch that holds a workflow change, and asks GitHub for a token of your repository alone, with Contents and Workflows write and nothing else. Every other request and push uses the run's token. The App's token expires an hour after Cutter mints it.
- To ask for the token, Cutter signs a JSON Web Token with the key, which GitHub takes as the App's for 5 minutes.
- git gets the App's token as it gets the run's: from a file that only the runner's user can read, which Cutter deletes once the push returns. Neither token is ever on git's command line, in its environment, or in the clone's `.git/config`.
- Cutter writes neither the key nor a token in the job's log, its summary, or its annotations. When GitHub refuses a request, Cutter writes the request and GitHub's status, and nothing of GitHub's answer.

## Who may release

Before 1.0.0, anyone who may push tags can release. That includes an automated agent whose account has the write role.

From 1.0.0 on, a release is a promise that the public interface keeps working, so a person makes it. A [tag ruleset](../how-to/release-1.0.md) lets only the accounts on its bypass list push a tag from `v1.0.0` on, and GitHub refuses the push from anyone else. GitHub matches that list by role, so an account with the admin role passes it, whether a person or an agent uses it.

That ruleset's pattern matches no package's tag. In a repository of several packages, each package's tag prefix needs a target of its own in the ruleset from 1.0.0 on, or anyone who may push tags can release a package's 1.0.0 and later versions: [Keep 1.0.0 and later a person's](../how-to/release-packages.md#keep-100-and-later-a-persons).

Cutter doesn't check who pushed a tag. GitHub enforces the ruleset at the push, before any workflow runs.

## Pinning Cutter

Your workflow runs whatever Cutter code its `uses:` line points at, with the permissions you grant. Pin a commit SHA, which nobody can move, and not a tag or a branch, which anyone with push access to Cutter could move to other code: [Pinning Cutter](../reference/README.md#pinning-cutter).

A run checks out Cutter's Ruby at the same commit you pinned, so the workflow file and the code it runs come from one commit.

## What Cutter doesn't protect against

- A person or agent with the admin role, or the App's key, can do anything those allow, with Cutter or without it.
- Your `record-command`, and your CI workflow's jobs, run with the rights you give them. Cutter doesn't limit them.
- A tag pushed on a commit you didn't mean to release is released if its CI passes and its version is the one its changelog calls for. Check the commit before you push the tag.
