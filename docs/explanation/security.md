# Tokens and permissions

Cutter's workflows push commits, create tags and releases, move branches, and revert commits in your repository. This page explains which credentials they use to do it, what each one can reach, and what you give up when you add one. Each workflow's [reference](../reference/README.md) lists the exact permissions it needs.

## The run's token

Every GitHub Actions job gets a token, `GITHUB_TOKEN`, that GitHub creates for it and that expires when the job finishes. Its rights are the ones your workflow grants it in `permissions:`, limited to your repository. A workflow that calls one of Cutter's can only pass on those rights, or fewer: GitHub doesn't let a called workflow raise them.

Cutter's release workflow and build cop use this token and nothing else, unless you give them a GitHub App. Nothing about it is stored where someone could steal it later.

The token has limits that shape what Cutter does:

- **A push made with it doesn't start a workflow,** apart from `workflow_dispatch`. After Cutter pushes a record commit or a revert, it starts your CI workflow by hand, and your per-push workflow if you have one. No `workflow_run` event comes when such a run ends, so the build cop learns the result from its schedule. With `watch: true`, it learns the result from its `watch` job instead.
- **It can't push a workflow file that no branch's tip has.** GitHub refuses a push made with it that adds such a file under `.github/workflows/`, or changes one to content that no branch's tip has there. The build cop asks with this token first, and where GitHub refuses to let it revert a commit that changed a workflow file, or bisect past it, leaves those to you. With a GitHub App, it does both, with the App's token.
- **It can't create a release whose target commit changes a workflow file** compared with your default branch. Cutter creates each release from a tag that exists already, and doesn't pass a target commit, which GitHub allows.
- **It can't point a branch, or a tag, at a commit with a workflow file that no branch's tip has.** The commit's files may each be on another branch, and [A GitHub App](../reference/release.md#a-github-app) shows how to check a commit. The release workflow asks GitHub with this token first. Only where GitHub refuses, and the commit's workflow files differ from your default branch's, does it use a GitHub App's token. Without an App there, it leaves `stable` where it is, releases nothing from the commit, or leaves the fixes for the release branch waiting, and says so. The same section lists each such step.
- **GitHub starts no workflow for a tag made with it.** So the run that tags its commit releases it, and no run for the tag follows. For a tag made with a GitHub App's token, GitHub starts the workflows that run on a push of it, and that run of your CI finds the release done.

## The permissions you grant

| Permission | Release workflow | Build cop |
| - | - | - |
| `contents: write` | creates the release, uploads its files, pushes the record commit, tags a commit it releases with no tag pushed, and carries fixes onto release branches. From 1.0.0 on, it also moves `stable` | pushes reverts and `bisect/` branches |
| `actions: write` | reads the run's jobs, downloads its artifacts, starts your CI | reads CI runs, runs failed jobs again, starts your CI |
| `issues: write` | lets the job file, update, and close the issues that say what a run left for a person. | the same, with `revert: true` |

The cut workflow's job needs `contents: write` alone, to make a commit through GitHub's API. That commit is on no branch, and changes only the lines of your version files that state a version. The release job checks that before it tags it, since any job of your run could have left it another one: [Permissions](../reference/cut.md#permissions). The version workflow's job needs `contents: read`.

The RubyGems.org workflow's job needs `contents: read`, `id-token: write`, and `issues: write`, and nothing else: [Permissions](../reference/rubygems.md#permissions). So does the npm workflow's: [Permissions](../reference/npm.md#permissions). The job with the PyPI action needs `id-token: write` and `issues: write` alone: [Permissions](../reference/pypi.md#permissions). The Homebrew workflow's needs `contents: read` and `issues: write`: [Permissions](../reference/homebrew.md#permissions). So does the Scoop workflow's: [Permissions](../reference/scoop.md#permissions). So does the WinGet workflow's: [Permissions](../reference/winget.md#permissions). The proven-commit workflow's job only reads, and needs `contents: read` and `actions: read`: [Permissions](../reference/proven.md#permissions).

The build cop with `revert: false` only reads, so that job needs `contents: read` and `actions: read`; raise both to `write`, and grant `issues: write`, when you set `revert: true`. Grant them on the job that calls Cutter, and keep `permissions:` empty, or read-only, at the top of the workflow, so your other jobs get none of them.

## A GitHub App

The build cop can take a [GitHub App](../reference/build-cop.md#github-app) whose token may change workflow files. With it, the build cop also reverts and bisects past the workflow changes for which GitHub refuses the run's token. The release workflow can take [the same App](../reference/release.md#a-github-app), and with it tags a commit, moves `stable`, or pushes to a release branch where GitHub refused the run's token for the workflow files.

The App's private key is a stored credential. Anyone who obtains it can push to your repository and change its workflows, for as long as the key works. Where you keep it determines who can read it:

- **A repository or organization secret** can be read by every workflow in your repository.
- **A secret of an environment** is available only to the jobs that use that environment. With the `app-environment` input, you tell the build cop's job which environment it uses, and you pass the key by name. The release workflow's `release` job takes the same input, and of its steps the release step and the record step read the key. Your other workflows can't read it, unless one of their jobs uses the same environment. The environment's rules for who may do that, such as required reviewers, are yours to set, and a required reviewer or a wait timer applies to every run of the build cop's job, so each run would wait for an approval or the timer: [Keep the key in an environment](../reference/build-cop.md#keep-the-key-in-an-environment).

Add the App only if reverting workflow changes by hand costs you more than the risk that remains. The same holds for cutting a release branch by hand once trunk has changed a workflow file.

Within the build cop's job, Cutter keeps the key and the token it mints from the key out of sight. It does the same in the release job's release step and record step. These hold in each:

- The key reaches Cutter's Ruby on standard input, after the run's token. It is never an argument, which other users of the runner could read in its process list, and never in an environment variable that a process Cutter starts would inherit.
- The build cop mints a token from the App only once GitHub has refused the run's token a revert that changes or may change a workflow file, or a `bisect/` branch at a commit before one on the branch that changes or may change one. The release workflow's steps mint one only once GitHub has refused the run's token a step at a commit whose workflow files differ from your default branch's: the record step for a move of `stable`, the release step for a tag or a version commit's push, and the carry step for a push onto a release branch, or one that creates it. Each asks GitHub for a token of your repository alone, with Contents and Workflows write and nothing else. Every other request and push uses the run's token. The App's token expires an hour after Cutter mints it.
- To ask for the token, Cutter signs a JSON Web Token with the key, which GitHub takes as the App's for 5 minutes.
- git gets the App's token as it gets the run's: from a file that only the runner's user can read, which Cutter deletes once the push returns. Neither token is ever on git's command line, in its environment, or in the clone's `.git/config`. The record step moves `stable`, and the release step makes a tag's reference, through GitHub's API, and git never gets the App's token there.
- Cutter writes neither the key nor a token in the job's log, its summary, or its annotations. As soon as it mints a token, it writes the workflow command `::add-mask::` and the token to standard output, so that GitHub's runner hides the token in the rest of the job's log. The runner doesn't echo that command into the log: in [`src/Runner.Worker/ActionCommandManager.cs`](https://github.com/actions/runner/blob/main/src/Runner.Worker/ActionCommandManager.cs), `AddMaskCommandExtension` has `public bool OmitEcho => true;`, and the runner echoes a command's line only when `!extension.OmitEcho`. When GitHub refuses a request, Cutter writes the request and GitHub's status, and nothing of GitHub's answer.

## Homebrew

Cutter's [Homebrew workflow](../reference/homebrew.md) pushes to your tap, another repository than the one it runs in, where the run's token can't push. So it needs a stored key: a [deploy key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys) of the tap, whose private half is a secret of your project.

**What the key reaches.** It can push to the tap, and to no other repository. There it can change every file, so also the formulas of other projects that share the tap. It doesn't end, and it stays when the person who made it leaves. Each project has a key of its own, so you can delete one, in the tap's **Settings** under **Deploy keys**, and the others go on working.

**Who could misuse it.** Whoever has the key decides what everyone installs who uses the tap. As a repository secret, the key can be read by any workflow of your project, on any branch, so by everyone who may push a branch there. As a secret of an environment, it goes only to runs of the branches and tags that the environment's rules allow. `cutter connect homebrew` gives the environment that your job names those rules, for trunk, your release branches, and your version tags, unless it has branch rules already. Then it takes the right to push to one of those.

**Whoever may push to the tap runs code in your job.** Homebrew reads a formula by running its Ruby, and Cutter has Homebrew check each formula before it pushes it. Such Ruby runs as the user of the job, on a runner where that user may do anything. Cutter gives Homebrew none of the job's variables, writes the key to a file only once Homebrew has ended, leaves no shell with the secrets waiting beside it, and turns off the job's access to your repository's caches. That keeps the secrets from Ruby that looks around, and not from Ruby that is written to read the memory of the processes beside it. Such a formula can get:

- the tap's key, which gives nothing new to someone who may push to the tap already; and
- the token of the run, until the job ends, which can read your project's contents and write its issues.

So this concerns you when people who may not write to your project may push to its tap. Give your project a tap of its own then.

`cutter connect homebrew`, which you run on your computer, acts through `gh`, GitHub's command line, with the login that `gh` has, and never sees that login. It makes the key in a folder that only you can open, gives GitHub both halves, and deletes the folder, also when you stop it.

## Scoop

Cutter's [Scoop workflow](../reference/scoop.md) pushes to your bucket with a stored key, a [deploy key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys) of the bucket, as the Homebrew workflow does with your tap.

**What the key reaches.** It can push to the bucket, and to no other repository. There it can change every file, so also the manifests of other projects that share the bucket. It doesn't end, and it stays when the person who made it leaves. Each project has a key of its own, so you can delete one, in the bucket's **Settings** under **Deploy keys**, and the others go on working.

**Who could misuse it.** Whoever has the key decides what everyone installs who uses the bucket, and a manifest can hold PowerShell that Scoop runs on their computers. As a repository secret, the key can be read by any workflow of your project, on any branch, so by everyone who may push a branch there. As a secret of an environment, it goes only to runs of the branches and tags that the environment's rules allow. `cutter connect scoop` gives the environment that your job names rules for trunk, your release branches, and your version tags, unless it has branch rules already.

**What runs in your job.** The job checks each manifest with Scoop's validator, which reads the manifest and runs nothing of it. So whoever may push to the bucket can't run code in your job, as they can in the Homebrew workflow's. The validator itself is code of Scoop's and of its libraries, which PowerShell loads from one commit of Scoop, each file checked against a SHA-256 that Cutter pins. It runs as the job's user, and gets none of the job's variables.

`cutter connect scoop` handles your `gh` login and the key as `cutter connect homebrew` does.

## npm

Cutter's [npm workflow](../reference/npm.md) publishes your packages with [trusted publishing](https://docs.npmjs.com/trusted-publishers), so you store no npm token. Its job asks GitHub for a token that GitHub signs for that job, and npm gives a token for one package in exchange, when the package has a trusted publisher that matches the job. npm says that such a token lasts about an hour, and no request of Cutter's ends one sooner. npm itself publishes in that job, since it signs where a package was built. So its process, and no other that Cutter starts, has the token that asks GitHub for the job's token in its environment, where npm reads it. The run's token never reaches npm.

npm compares your repository, the file name of your CI workflow, and the environment. It doesn't compare Cutter's workflow, as RubyGems.org does. So any job of your CI workflow that has `id-token: write` can publish the package, with any content, in a run for any branch or tag. Grant `id-token: write` on the `npm` job alone, and to limit it to the runs you choose, keep the job in an environment: [Let only some runs publish](../how-to/publish-to-npm.md#let-only-some-runs-publish).

`cutter connect npm`, which you run on your computer to set packages up, uses the npm there. When you are logged in, npm uses that login. When you aren't, `cutter` has you log in, keeps the login in a folder that only you can open, and ends it when it is done, so that no other program on your computer can use it. The one-time code of your second factor is in a file there while npm reads it, and never in a command line. A computer that loses power, or a `cutter` that is killed with no chance to clean up, leaves that folder and the login behind: end the login at [npmjs.com](https://www.npmjs.com/settings/~/tokens).

npm takes a version only once, so a version once published can't be replaced. Once Cutter has published one, no token has to be able to publish the package any more, and npm recommends [turning that off](https://docs.npmjs.com/trusted-publishers) in the package's settings.

## PyPI

Cutter's [PyPI action](../reference/pypi.md) uploads your wheels with [trusted publishing](https://docs.pypi.org/trusted-publishers/), so you store no PyPI token. Its job asks GitHub for a token that GitHub signs for that job, and PyPI gives a token in exchange, when a project has a trusted publisher that matches the job. PyPI's token works for 15 minutes, and uploads to each project whose publisher matches. `uv`, which uploads, reads it from its environment, and no other program that Cutter starts has it.

PyPI compares your repository, the file name of the workflow with the job, and the environment. It doesn't compare the branch. So any job of that workflow that has `id-token: write` can publish the project, with any content, in a run for any branch or tag, and whoever can push a branch can change the workflow there. Grant `id-token: write` on the `pypi` job alone, don't give that job another step, and to limit it to the runs you choose, keep the job in an environment: [Let only some runs publish](../how-to/publish-to-pypi.md#let-only-some-runs-publish).

`cutter connect pypi`, which you run on your computer to set projects up, never sees your PyPI password or a token. It shows you which page of pypi.org to open, and what to enter there.

## RubyGems.org

Cutter's [RubyGems.org workflow](../reference/rubygems.md) pushes your gem with [trusted publishing](https://guides.rubygems.org/trusted-publishing/), so you store no RubyGems.org key. Its job asks GitHub for a token that GitHub signs for that job, which says which repository, workflow, and environment the job runs in. RubyGems.org gives a key for the token when a trusted publisher of your gem matches it, and the key pushes only to the gems whose publishers match, for 15 minutes. Within the job, the run's token and the token that asks GitHub for the job's token reach Cutter's Ruby on standard input, and the key stays in Cutter's process: it is in no file, environment variable, or argument, and the runner hides it in the job's log.

A trusted publisher for Cutter's workflow holds your repository and `setdef/Cutter/.github/workflows/rubygems.yml`, and RubyGems.org takes the token whichever release or commit of Cutter a job pins. So any workflow in your repository that calls Cutter's `rubygems.yml` can push your gem, from any branch or tag, as can anyone who may push such a workflow. Cutter's workflow pushes only the `.gem` files of a release that GitHub has published, so such a job pushes what your releases' pages list, and anyone who may publish a release on GitHub, or push a workflow that publishes one, can push a gem. To limit pushes to the runs you choose, keep the job in an environment whose rules allow only trunk, your release branches, and your version tags, and enter its name in the trusted publisher: [Let only some runs push](../how-to/push-gems.md#let-only-some-runs-push).

`cutter connect rubygems`, which you run on your computer to set a gem up, asks for your RubyGems.org password, since RubyGems.org gives a key for nothing else. It reads the password with the terminal's echo off, sends it to rubygems.org alone, and gets a key that lasts 10 minutes and can push gems and change trusted publishers for every gem of your account. The password and the key stay in the memory of `cutter` until it ends, and RubyGems.org takes the key until it expires. To see everything it will do before you type a password, run it with `--dry-run`.

RubyGems.org doesn't let anyone push a version twice, so a release once pushed can't be replaced, only yanked.

## WinGet

Cutter's [WinGet workflow](../reference/winget.md) opens requests in Microsoft's repository, from a fork that a second GitHub account owns. So it needs a stored token of that account: a [classic personal access token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#personal-access-tokens-classic) with the scope `public_repo`. GitHub has nothing narrower that can open a request in a repository of somebody else's.

**What the token reaches.** It can write to every public repository that the account can write to, and read what is public. It reaches no private repository, and can't change workflow files. It doesn't end, though GitHub removes one that nobody used for a year. To take it back, sign in as the account, and delete it in its [tokens](https://github.com/settings/tokens).

**Use an account for this alone.** The token then reaches a fork, and nothing that anybody installs from. `cutter connect winget` refuses an account that can write to your project, since whoever had the token could release your project then. It doesn't check what else the account may write to, so don't give the account rights anywhere.

**Who could misuse it.** Whoever has the token can propose versions of any app in the account's name, yours included. Microsoft's checks and reviewers stand between such a request and the people who install your app. As a repository secret, the token could be read by any workflow of your project, on any branch, so by everyone who may push a branch there. So `cutter connect winget` takes only a job that names an environment, and gives that environment rules for trunk, your release branches, and your version tags, unless it has branch rules already. Then it takes the right to push to one of those. When several projects share the account, a token that leaks from one can change the open requests of the others.

Within the job, both tokens reach Cutter's Ruby on standard input, and neither is in its environment, a file, or an argument. The two programs that Cutter starts, Windows' `tar` and WinGet, get neither. The job downloads WinGet from Microsoft's release on GitHub, and checks its SHA-256 against the one in Cutter's `mise.toml` before it unpacks anything. It never runs your app.

`cutter connect winget`, which you run on your computer, reads the token with the terminal's echo off, and keeps it in memory until it ends. It sends the token to github.com, and to `gh`, on its standard input, which encrypts it for GitHub. It never sees the password of either account.

## Who may release

Anyone who may push to trunk releases: a commit whose changelog lists something new is released by the run that tests it, once every job of that run passes. The same holds for a `release/X.Y` branch. That includes an automated agent whose account has the write role, before 1.0.0 and after it. Anyone who may push tags can also release every version but 1.0.0 by pushing its tag. With `release-without-tag` set to `false`, only a pushed tag releases.

A run takes trunk's name from the settings file at the commit it is for. So anyone who may push a branch can release from it, with a commit whose file names that branch as trunk and whose CI workflow runs there. That gives nobody a further right: whoever may push a branch can also change the workflows on it, and those get a token with whatever permissions they ask for. A rule that lets only some accounts push to trunk therefore doesn't limit who can release. Give the write role only to accounts that may.

1.0.0 alone is a person's: no changelog entry calls for it, so [Cutter never picks it](versions.md#100), and no run releases it without its tag. Every release after it is made as the releases before it are.

A [tag ruleset](../how-to/release-1.0.md) that targets exactly `v1.0.0` lists the accounts that may push that tag, and GitHub refuses the push from anyone else. GitHub matches that list by role, so an account with the admin role passes it, whether a person or an agent uses it.

That ruleset's target doesn't match any package's tag. In a repository of several packages, each package's 1.0.0 tag, such as `invoice/v1.0.0`, needs a separate target in the ruleset, or anyone who may push tags can release that package's 1.0.0: [Keep each package's 1.0.0 a person's](../how-to/release-packages.md#keep-each-packages-100-a-persons).

A package's patch of an older version, such as `invoice/v1.0.1`, is released from the package's release branch, `invoice/release/1.0`, by the branch's passing run or by a pushed tag. Anyone who may push branches can push a branch with that name, as anyone can push `release/1.0`. Cutter releases the version only when its commit is on trunk or on that branch and its CI run passed.

Cutter doesn't check who pushed a tag. GitHub enforces the ruleset at the push, before any workflow runs.

## Pinning Cutter

Your workflow runs whatever Cutter code its `uses:` line points at, with the permissions you grant. Pin the tag of an immutable release. GitHub lets nobody move that tag, with push access to Cutter or without, so your workflow runs the same code until you change the line. Every release of Cutter from v0.10.0 on is immutable.

Anyone with push access to Cutter can move a branch, or the tag of a release that isn't immutable, to other code. So don't pin a branch, and for v0.9.3 or an earlier release, pin the full SHA of its commit, which nobody can move: [Pinning Cutter](../reference/README.md#pinning-cutter).

A run checks out Cutter's Ruby at the commit your pin points at, so the workflow file and the code it runs come from one commit.

Each of Cutter's jobs also downloads the Ruby it runs that code with, from a release of [outfit-rb/builds](https://github.com/outfit-rb/builds) on GitHub. That commit holds the archive's URL and its SHA-256, in `mise.toml`. The job checks the archive's SHA-256 against that one, and doesn't unpack or run an archive that differs. So the Ruby, too, changes only when you change your pin.

## What Cutter doesn't protect against

- A person or agent with the admin role, or the App's key, can do anything those allow, with Cutter or without it.
- Your `record-command`, and your CI workflow's jobs, run with the rights you give them. Cutter doesn't limit them.
- A tag pushed on a commit you didn't mean to release is released if its CI passes and its version is the one its changelog calls for. Check the commit before you push the tag.
