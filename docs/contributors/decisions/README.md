# Architecture decisions

Each file in this folder records one architecture decision: a choice that the structure of Cutter rests on, and that would take a rewrite of a large part of it to undo. Each record covers the problem, the options weighed, the reasons for the choice, and what it costs. What the chosen design does for Cutter's users is in [the user documentation](../../README.md), which Cutter's code is built to, and how a part works, and why, is in its design document, such as [the release workflow's](../design/release.md) or [the command line's](../design/cli.md).

The records follow [MADR](https://adr.github.io/madr/) 4.0.0. A record's status is `proposed` until the code does what it says, and `accepted` from then on. A record that stops being true is replaced by a new record with the next number and deleted, so every record here is current. Numbers are never reused.

The keeper of this log writes and numbers the records. Anyone else who needs a decision recorded describes it in an issue, with its options and evidence, for the keeper to record.

| Number | Decision | Status |
| - | - | - |
| [0002](0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) | Cutter's workflows run Cutter's Ruby from a checkout of Cutter at the commit the caller pinned, with only Ruby's standard library. | accepted |
| [0004](0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md) | The build cop keeps no state between runs, and decides each branch's next step from GitHub's answers alone. | accepted |
| [0005](0005-the-build-cop-uses-a-github-apps-token-only-where-github-refuses-the-runs-token.md) | The build cop uses a GitHub App's token only where GitHub refuses the run's token. | accepted |
| [0010](0010-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md) | A release runs in the calling project's CI run that tested its commit, with the run's token, and with a GitHub App's token only where GitHub refuses the run's token. | accepted |
| [0011](0011-cutter-writes-a-projects-version-files-by-declarations-in-a-commit-before-the-run-that-releases-the-version.md) | Cutter writes a project's version files by declarations, in a commit before the run that releases the version. | accepted |
