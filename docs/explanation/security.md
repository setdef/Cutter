# Tokens and permissions

Cutter pushes commits, makes tags, and reverts commits in your repository. This page is about what lets it do that, what somebody could do with it, and what you decide.

## The token of each run

GitHub gives every job a token that works for your repository alone and ends with the job. Cutter releases with that one, and with the permissions that you give each job. There is no key to store, and so none to steal.

Give the permissions to the jobs that call Cutter, as the examples do, and keep `contents: read` at the top of the workflow. Your own jobs then can't push.

GitHub limits this token in two ways that shape how Cutter works:

- **A push made with it doesn't start a workflow.** So Cutter's commit doesn't start a second run. When Cutter does want a run, as after a revert, it asks for one.
- **It can't push to another repository, or push some changes to workflow files.** For those, Cutter needs [a GitHub App](#a-github-app), or leaves the step to you.

## Code that runs with it

`prepare` runs before your tests, and it can push. That is the price of testing the very commit that is released. It runs Cutter's code, and one piece of yours, if you have it: the [`record-command`](../reference/settings.md#record-command). Cutter keeps the token out of that command's environment. But the command runs on the same computer as Cutter, so treat it as code that could push. It comes from your trunk, and whoever can push there can do so without it.

No other job of Cutter's runs your code. `release` publishes the files that your jobs built, and doesn't open them.

## A GitHub App

An App can do two things that a run's token can't: push changes to workflow files, and push to another repository, such as your Homebrew tap. Its price is a key that has to be stored. Whoever gets it can push to your repository and change its workflows, for as long as the key works.

Keep it in an environment that only your trunk and your release branches may use. Then a workflow on somebody's branch can't read it. In your project, Cutter asks GitHub with the run's token first, every time, and uses the App only for a step that GitHub refused. It gets a token that ends after an hour, and another for a job that still needs one then, hides each in the log, and never writes the key anywhere.

The key opens every repository that the App is installed on, so install it only where Cutter needs it. If you don't publish through Homebrew or Scoop, you're likely better off without one: reverting a workflow change by hand now and then costs less than guarding a key. [A GitHub App](../reference/github-app.md) shows how to set one up.

## Who may release

Whoever may push to trunk may release. That is the point of Cutter, and it's worth saying plainly, since it holds for automated agents too. A commit with a changelog entry reaches your users as soon as its tests pass.

The same goes for release branches. Anyone who may push to your repository can make a branch called `release/1.0`, and release a fix from it.

1.0.0 is different. Cutter never makes its tag, so a rule on GitHub can keep it to your admins: [Release 1.0.0](../how-to/release-1.0.md).

So if you want fewer people to release, let fewer people push to trunk. And since your tests are what stands between a push and your users, a test that you skip is a check that nobody makes.

## Pinning Cutter

Your workflow runs whatever code its `uses:` line points at, with your permissions. So point it at a release of Cutter's. GitHub lets nobody move the tag of an immutable release, not even Cutter's maintainers, and every release from v0.10.0 on is one. The code changes only when you change the line.

Each job also downloads the Ruby that it runs on. Cutter checks that against a checksum that is part of the same release.

## Publishing elsewhere

A registry has to know that a package comes from you. How it knows decides what somebody could steal.

### RubyGems.org, npm, and PyPI

These trust your workflow itself, so you store nothing. GitHub signs a statement that says which repository and which environment a job runs in, and the registry gives that job the right to publish, for minutes.

The environment is what makes this safe. Without one, any branch would do, and whoever can push a branch to your repository could publish from it. `cutter connect` makes the environment and allows only your trunk, your release branches, and your version tags in it.

None of the three takes a version twice. A bad version can be yanked or deprecated, and never replaced.

### Homebrew and Scoop

These read a repository of yours, a tap or a bucket. Cutter pushes there with [your GitHub App](#a-github-app), so you store no key beyond the App's. Whoever has that key decides what your users install next, so it deserves the care of a password.

Homebrew needs one more precaution. It reads a formula by running it, as Ruby code, so whoever can push to your tap can run code wherever Homebrew checks it. So Cutter has Homebrew do that in a job without the App's key. A second job has the key, works out each formula again without running it, and pushes only what the check passed. The worst that code in your tap can do there is let its own faults through.

Scoop's check only reads the manifest.

### WinGet

This one takes a stored token, and there is no way around it. WinGet reads a repository of Microsoft's, and a version gets in by a pull request. GitHub lets an App act only where it's installed, and Microsoft won't install yours. A fine-grained token can't [contribute to a repository that you aren't a member of](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens) either. That leaves a classic token.

A classic token reaches everything that its account can write to. Yours can write to all your projects. So Cutter takes the token of a second account, which owns a fork and nothing else. If that token leaks, somebody can propose versions in the account's name, which Microsoft reviews. It is a nuisance to set up, and you do it once for all your projects.

## What Cutter can't protect you from

- An admin can do anything, with Cutter or without it.
- Your own jobs run with the permissions that you give them.
- A change that passes your tests and is still wrong gets released.
