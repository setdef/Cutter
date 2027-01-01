# Why Cutter releases the way it does

You push a change to trunk, with a line in the changelog. A few minutes later there is a release, and nobody picked a version number, made a tag, or asked anyone to stop pushing. This page is about why that works, and what it costs.

For the steps, see [Release a version](../how-to/release.md). For how Cutter chooses the number, see [How Cutter picks a version](versions.md).

## Everything happens on trunk

Cutter is for people who practice [trunk-based development](https://trunkbaseddevelopment.com/): everyone commits to one branch, the trunk, and keeps it fit to release at every commit. Yours may be called `main`, `trunk`, or anything else.

If trunk is always fit to release, a release doesn't need a branch of its own, a freeze, or a meeting. It needs somebody to choose a commit. Cutter chooses the one you just pushed, as soon as its tests pass. So each release is small, and when one goes wrong, there is little to search through.

## One commit says what was released

Before the tests run, Cutter adds one commit on top of yours. It has the new version number, in each file of yours that states one, and a heading in the changelog with that number and today's date. If your project has a [`record-command`](../reference/settings.md#record-command), its changes are in the commit too. Your tests and your build then run on that commit, and Cutter tags it only once they pass.

The order matters, because a tag can point only at a commit that exists. Someone who installs your project straight from the tag `v1.4.1` gets the files of that commit. If the number were written afterward, their copy would say 1.4.0, and Bundler, which goes by the number, would refuse it for a project that needs 1.4.1. Someone who opens the changelog at the tag would find the release's changes under "Unreleased".

Writing it first also means that nothing goes out untested. A version number can break a build, as when a lockfile disagrees with it, and here the tests see it before anyone else does.

### The other ways to do it

**Leave the number out of the source.** The authors of trunkbaseddevelopment.com [recommend this](https://trunkbaseddevelopment.com/youre-doing-it-wrong/): the version belongs to the release, so the build should be told the number, and nobody should commit it. That keeps trunk's history cleaner, and it is a good choice for software that people get only as a built package. It breaks for a project that people install from its tag, since no build stands between the tag and them. Cutter serves both kinds in one way, so it commits the number. A project whose source doesn't state its number can leave it so: Cutter's commit then has the changelog alone.

**Test first, then commit the number.** That commit needs a test run too, so each release would take two. In a project whose tests take an hour, that is an hour more for every release.

**Tag a commit beside trunk.** Cutter could put its commit next to trunk instead of on it, and never race with anyone's push. But the tag would then be on no branch, `git describe` on trunk would miss it, and the release would come from somewhere that nobody works. Releases belong on trunk.

## When the tests fail

Writing the number first has a price. For as long as the tests run, the number in your files is of a version that isn't out yet, and may never be.

So Cutter's [build cop](build-cop.md) takes Cutter's commit back. It does that before anything else, because that commit moved your changelog entry under the new heading, and reverting your commit first could conflict with that. Nothing was tagged, so the number is free, and the next release gets it. Then the build cop finds the commit that broke trunk, and reverts it. Cutter doesn't start another release until trunk is green.

The same goes for a version that ends any other way, as when you cancel its run, GitHub skips a job, or somebody reverts a change that is in it. Such a version won't come out any more, and as long as its commit is on trunk, no other can. So the build cop takes the commit back even when trunk is green, and a later release has the changes.

Your trunk then has two commits that cancel out. That is untidy, and it is the trade: a little noise after a broken push, for one test run in every release that works.

## A skipped job holds a version back

A job that GitHub skipped counts for Cutter as one that hasn't passed. That may surprise you, since GitHub [reports such a job as a success](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions), and lets a pull request merge with one.

Cutter can't tell whether you meant it. GitHub's answer says that a job was skipped, and nothing of why. An `if:` that rightly leaves the tests out for a change to a page looks the same there as one with a typo, which is false for every change. If Cutter took both for a pass, code that nobody tested would go out with each release, and nothing would turn red.

A setting with the names of the jobs that may be skipped wouldn't tell the two apart either. The job with the typo is one that you mean to skip now and then, so its name would be on the list.

So you say it in the workflow: the job runs, and its steps are skipped. Cutter takes that for a pass. GitHub can skip a job because of the `if:` of another one, which is easy to overlook, while a step has its condition right beside it. That isn't proof. A mistake in the condition of a step leaves the tests out just as quietly, so when in doubt, have the job do its work: [Leave out work that a change doesn't need](../how-to/leave-out-work.md).

## What others push meanwhile

People don't stop pushing while a release is on its way. What they push before Cutter's commit is in the release, and is tested with it. What they push after it isn't, and waits for the next one. The run tests Cutter's commit by its name, not whatever is newest, so nobody else's change gets into a release by accident.

When someone's broken commit is already on trunk, Cutter's commit lands on top of it, and the tests fail for both. The release waits until trunk is put right. A release that skipped the broken commit would be one that nobody had tested.

## Older versions

Some people can't take your newest version yet. Someone on 1.0 who needs a fix may not want what 1.1 added, and can't take what 2.0 broke.

So you fix the bug on trunk, and Cutter cherry-picks the fix onto a branch for the older version, such as `release/1.0`, and releases 1.0.1 from there. Trunk comes first, because a fix made on the older branch is easy to forget, and the bug then returns in your next release.

Cutter makes that branch the first time a version needs a fix, from the version's tag. Making one earlier gains nothing: a branch made from the same tag a year later is the same branch. This is what trunkbaseddevelopment.com calls [late creation of release branches](https://trunkbaseddevelopment.com/branch-for-release/#late-creation-of-release-branches).

Where Cutter departs from that site is in who cherry-picks. There, one person does, and weighs each fix. Cutter follows a policy that you write once, and lets the tests on the older branch decide. A fix that fails there is taken off again. That suits a project whose maintainers would otherwise mean to do it, and not get around to it.

Before 1.0.0, Cutter does none of this unless you ask. A young project breaks things often, and few would thank it for ten branches. Projects that mean to stay below 1.0.0 for years can [turn it on](../how-to/patch-release.md).

## Only a person releases 1.0.0

Every other version follows from what changed. 1.0.0 is a promise: from then on, a breaking change raises the first number. No changelog entry can make that promise for you, so Cutter never does, and leaves it to you: [Release 1.0.0](../how-to/release-1.0.md).

You push its commit and its tag together. Every other version gets its tag only once its tests have passed, so you may wonder why you don't wait for them too. When the tests end, Cutter tags its commit at once. A person may have gone to lunch by then. Until they came back with the tag, trunk would state a version that isn't out, and nothing else could be released, for an hour or for a week. With both in one push, the run that tests 1.0.0 also publishes it, and nobody has to come back for it.

The price is a tag that is there before anyone knows whether the tests pass. If they fail, nothing goes out, but you have to delete the tag and revert the commit before Cutter goes on. That is rare on a trunk where every commit is fit to release, since 1.0.0 adds only the number and the heading. So nobody has to stop pushing for it, and you don't have to wait until trunk is quiet.

## Packages go out after the release

Cutter publishes on GitHub first, and then to each package registry and package manager that you choose. GitHub's page can be the record of what went out only if no registry ever has a version that GitHub lacks.

A registry can be down, or refuse a package for a reason that has nothing to do with your commit. So a job that can't publish stays green, and files an issue. If it failed, the build cop would revert a change that people already have.

Most of the time, a person then puts something right, and runs the job again. RubyGems.org's [limit on pushes](../reference/rubygems.md#rubygemsorgs-limit-on-pushes) is the exception. A release of hundreds of gems can reach it partway, and nobody can do anything but wait. If the job waited, it would hold a runner for hours. So it stops, and the build cop, which runs on a schedule anyway, runs it again later. Meanwhile, GitHub has all of the release's gems, and RubyGems.org has some of them. Cutter files the issue even so, since a project without the build cop would otherwise never hear of the gems that wait.

No version waits for a person's approval. Its commit has passed every test you gave it, and a person who approves each version is the person that the release was meant to do without. So whoever may push to your trunk decides what reaches your users: [Who may release](security.md#who-may-release).

Your first contact with a registry is the exception, since each one has to learn once that the package is yours. `cutter connect` does as much of that as it can: [Tokens and permissions](security.md#publishing-elsewhere).

## What it costs

- **Two commits after a broken push** that had a changelog entry: Cutter's, and the one that takes it back.
- **One line in each job that checks out your code,** `ref: ${{ needs.prepare.outputs.commit }}`. A job without it tests or builds the commit before Cutter's, so `cutter lint` looks for it.
- **A release for every change you write down.** Write down each change that people can notice, in the commit that makes it, since people who depend on trunk read in the changelog what has changed since the last release. To hold a change back, land it behind a feature toggle that is off, where nobody can notice it, and add the entry in the commit that turns the toggle on.
- **Test runs on each older version** that still takes fixes.
- **A runner for each job, even one with nothing to do.** It takes seconds, which GitHub counts as a minute in a private repository.
- **One release at a time.** The next change waits until the version before it is out, or taken back.
