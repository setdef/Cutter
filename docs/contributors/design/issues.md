# The design of Cutter's issues

This page is for the people who change how Cutter files issues. When a run of the build cop or the release workflow leaves work that no later run does by itself, Cutter files an issue in the calling repository, so that a person hears of it without opening the run ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)). Which runs file which issues is in [the build cop's design](build-cop.md#failing-or-filing-an-issue) and [the release workflow's](release.md#issues-for-a-person).

## One desk for both workflows

Each workflow turns what its run left undone into concerns, and hands them, with the keys of the problems it found gone, to one desk. The desk is the only code that finds, writes, and closes issues, and it reaches GitHub through `Issues::_Tracker`, a port apart from either workflow's. So the two workflows file the same way, and neither workflow's GitHub port grows the methods of the other's. A run with issues off gets `Issues::NOBODY`, which behaves as if issues didn't exist; the build cop also gets it whenever it doesn't revert.

The desk returns the run's exit status instead of telling the workflow whether it reached a person. Each workflow computes the status it would have without issues and hands it over, so turning issues off changes one object and no workflow tests a flag. A boolean lost because both workflows would then hold the same choice of status.

A run that files an issue for each problem succeeds, and one that can't file fails, apart from [a run of the caller's CI for a branch](release.md#a-failure-in-a-run-for-a-branch). Failing as well lost: a red run reaches nobody who doesn't open it, and a person who does would hear of the problem twice.

## Finding an issue with no state

A run keeps nothing between runs ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)), so it finds the issue for a problem in GitHub's answers alone. It lists the open issues with the label `cutter`, keeps those whose author is `github-actions[bot]`, which leaves out a person's issue that someone labeled, and reads the problem's key from a hidden marker on the body's first line. The other ways to find an issue each lost:

- **The title as the key.** A person may retitle an issue, and the next run would file a second one.
- **The marker alone, without the label.** A repository's open issues can run to thousands, a request for each 100, in every run.
- **GitHub's search for the marker's text.** GitHub's docs say that search has stricter rate limits, and don't say how soon it finds a new issue, so a run soon after another could miss the first run's issue and file a second.
- **The list's `creator` filter, in place of the label.** GitHub's docs don't say whether it takes a bot's name, while they document the `labels` filter.

## What an issue says

The body gives the run's messages in a fenced code block. GitHub doesn't link a mention or an issue reference inside code, so it notifies nobody of a name from the calling repository, such as `packages/@acme/a.js` or a job named with `#12`. Escaping each name in Markdown, as the build cop's summary does, lost: no doc says whether GitHub finds mentions before or after it reads the escapes, and no run of Cutter's may mention anyone.

A run edits the body of the open issue while its problem lasts, so the body links the newest run. A comment for each run lost, because GitHub notifies every subscriber of each comment, and the build cop runs twice an hour. The run that closes an issue adds a line to its body in the request that closes it.

The build cop leaves a branch's issue open while it runs jobs again, bisects, or waits there. Closing it then lost: a failure from outside the repository turns each push's run red, and each new red run starts with a rerun, so a person would get a new issue for every push.

The issue about an entry under a dated section stays open until a person closes it. A run compares the changelog with the newest release, so after the next release it finds nothing amiss whether or not anyone dealt with the entry, and closing the issue then would claim that the work was done.

## Traps

- **A person can hide an issue from Cutter** by removing the label `cutter` or editing the first line. Cutter then files another for the same problem.
- **A secondary rate limit can read as a refusal.** GitHub may answer one with a 403 that carries neither `retry-after` nor an `x-ratelimit-remaining` of 0, and Cutter can't tell it from a refusal of the caller's setup. The build cop then files its `build-cop setup` issue, which a later run closes. Filing creates content, which GitHub limits more tightly than reading, so the desk can meet such a 403 too, and then it advises granting `issues: write`, a setting that is already right.
- **Two runs at once can file two issues for one problem.** A run lists the open issues and then files, and nothing stops another run between the two. Only the release workflow's runs can. The build cop's runs that file share one queued group, and its watch files only the watch's issue. The release workflow's runs that may release share the group `cutter-release`, but when a caller sets the input `release-without-tag` to `false`, each run for `trunk` or a release branch has a group to itself, and such a run still finishes an earlier release, so it can file a release's issue while the run for its tag files it too. A later run updates the first issue it finds and closes every issue of a problem it finds gone.
- **`release stable` after a person moves `stable`.** The issue stays open until a release's record step looks at `stable` again; a run for a branch with nothing to record doesn't.
- **What the tests can't show.** The stand-in for GitHub's API answers what each test tells it to. These rest on GitHub alone: that GitHub creates the label `cutter` when the run's token files the first issue with it; that it answers an empty list for a label that doesn't exist yet; that it gives `github-actions[bot]` as the author of an issue the run's token files; that it notifies nobody of an edited body; and that it links nothing inside code in a body or a title.

## What it doesn't do

- It never assigns an issue to anyone, and never comments on one. A run says what it found in the body alone, as [What an issue says](#what-an-issue-says) explains.
