# Why the build cop reverts

When a commit breaks trunk, Cutter's build cop reverts it, without waiting for its author. That can feel harsh. This page is about why it's kind, and how the build cop avoids blaming the wrong commit.

## A red trunk stops everyone

In [trunk-based development](https://trunkbaseddevelopment.com/), everyone works from one branch. While it's red, nobody can tell whether their next change breaks anything, and nothing can be released. The longer it stays red, the more commits pile onto it, and the harder it gets to tell which one was at fault.

A fix takes as long as somebody needs to find the cause, write it, and test it. A revert takes a minute. The author then works on the fix in peace, with nobody waiting. The site calls this [powering through broken builds](https://trunkbaseddevelopment.com/observed-habits/#powering-through-broken-builds), and its [build cop](https://trunkbaseddevelopment.com/observed-habits/#build-cop) is a person. Cutter's works nights.

It also changes how you push. You can run your fastest tests on your computer, push, and go on, because anything they missed is caught before it's released.

## First, Cutter's own commit

When a failed run was testing a release, trunk has a commit of Cutter's on top of yours, with the version number and the dated heading. The build cop takes that one back first. The release isn't happening, so the number shouldn't be there, and with it out of the way, your commit reverts cleanly.

Sometimes that alone turns trunk green. Then the version number itself broke something, such as a test that expects the old one. No commit of yours is to blame, so none is reverted, and you get an issue.

## Being sure

A build cop that reverts good commits is worse than none. Three things can make a good commit look bad.

**A test that fails now and then.** The build cop runs a failed job again before it does anything. If it passes, that's the end of it.

**Something outside your repository.** A service goes down, or a dependency gets a security advisory, and the next commit to be tested looks guilty. So the build cop tries the commit before it, too. If that one fails now, though it passed yesterday, no revert would help. The build cop waits, and looks again by itself for a day.

**The order of things.** Suppose the commit failed at noon, and the one before it passed at one. An outage that ended at half past twelve would look the same. So the build cop waits for a failure on each side of the pass: the commit fails, the one before it passes, and the commit fails again. Only then does it revert.

It isn't perfect. An outage that ends within the few minutes of the last two tries can still mislead it. Closing that gap would leave trunk red longer after every commit that is really broken, and that seemed the worse trade.

## Finding one of many

When eight commits are pushed at once, one run tests them all. If it fails, any of them could be the cause. The build cop tries the one in the middle, then the middle of the half that is left, and has its answer after three tries. It reverts that one, and leaves the others.

If each push gets its own run, there is nothing to search. That costs more runs, and is worth it when your tests are fast: [Testing several pushes in one run](../reference/build-cop.md#testing-several-pushes-in-one-run).

## What it leaves to you

The build cop reverts only when it's sure that the revert does what it should. A merge commit, a revert, or a commit whose lines others have changed since needs a person to think. In those cases, trunk stays red, and you get an issue that says why.

A commit whose fault no run showed at the time needs a person too. Suppose that a run builds a package only when it releases it, and a push breaks that build. Nobody hears of it until the package's next release, days later. The build then fails at the newest commit and at the one before, so the build cop has nothing to tell them apart by, and reverts neither. That is why each push gets its tests and its builds, except for those that [it can't affect](../how-to/leave-out-work.md).

## What it costs

- An author finds their change gone from trunk. The message of the revert has a link to the run that failed.
- Each commit that breaks trunk costs a run or two more than it would have, to be sure.
- The build cop runs on a schedule, and one of its jobs waits while a run goes on, which uses some of your GitHub Actions minutes in a private repository.
