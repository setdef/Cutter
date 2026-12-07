# The design of Cutter's issues

This page is for the people who change how Cutter files issues. When a run of the build cop or the release workflow leaves work that no later run does by itself, Cutter files an issue in the calling repository, so that a person hears of it without opening the run ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)). Which runs file which issues is in [the build cop's design](build-cop.md#failing-or-filing-an-issue) and [the release workflow's](release.md#issues-for-a-person).

## One desk for both workflows

Each workflow turns what its run left undone into concerns, and hands them, with the keys of the problems it found gone, to one desk. The desk is the only code that finds, writes, and closes issues, and it reaches GitHub through its own port, `Issues::_Tracker`. So the two workflows file the same way, and neither workflow's GitHub port grows the methods of the other's. A run with issues off gets `Issues::NOBODY`, which behaves as if issues didn't exist; the build cop also gets it whenever it doesn't revert.

The desk returns the run's exit status instead of telling the workflow whether it reached a person. Each workflow computes the status it would have without issues and hands it over, so turning issues off changes one object and no workflow tests a flag. A boolean lost because both workflows would then hold the same choice of status.

## Finding an issue with no state

A run keeps nothing between runs ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)), so it finds the issue for a problem in GitHub's answers alone: the label `cutter` narrows the list, the author `github-actions[bot]` rules out a person's issue that someone labeled, and a hidden marker on the body's first line holds the problem's key. The other ways to find an issue each lost:

- **The title as the key.** A person may retitle an issue, and the next run would file a second one.
- **The marker alone, without the label.** A repository's open issues can run to thousands, a request for each 100, in every run.
- **GitHub's search for the marker's text.** GitHub's docs give search stricter rate limits and don't say how soon it finds a new issue, so a run soon after another could miss the first run's issue and file a second.
- **The list's `creator` filter, in place of the label.** GitHub's docs don't say whether it takes a bot's name, while the `labels` filter is documented.

## What an issue says

The body gives the run's messages in a fenced code block. GitHub doesn't link a mention or an issue reference inside code, so a name from the calling repository, such as `packages/@acme/a.js` or a job named with `#12`, notifies nobody. Escaping each name in Markdown, as the build cop's summary does, lost: no doc says whether GitHub finds mentions before or after Markdown reads the escapes, and no run of Cutter's may notify anyone.

A run edits the body of the open issue while its problem lasts, so the body links the newest run. A comment for each run lost, because GitHub notifies every subscriber of each comment, and the build cop runs twice an hour. Closing adds a line to the body in the same request that closes.

## Traps

- **A person can hide an issue from Cutter** by removing the label `cutter` or editing the first line. Cutter then files another for the same problem.
- **A secondary rate limit can read as a refusal.** GitHub may answer one with a 403 that carries neither `retry-after` nor an `x-ratelimit-remaining` of 0, and Cutter can't tell it from a refusal of the caller's setup. The build cop then files its `build-cop setup` issue, which a later run closes. Filing creates content, which GitHub limits more tightly than reading, so the desk can meet such a 403 too; its advice to grant `issues: write` then puts nothing right.
- **Two runs at once can file two issues for one problem.** A run lists the open issues and then files, and nothing stops another run between the two. The build cop's main runs share one queued group, but its watch has its own group, the release workflow's run for a tag and a run for a branch are in different groups, and each run for a branch Cutter releases nothing from has a group of its own. A later run updates the first issue it finds and closes every issue of a problem it finds gone.
- **`release stable` after a person moves `stable`.** The issue stays open until a release's record step looks at `stable` again; a run for a branch with nothing to record doesn't.
- **What the tests can't show.** The stand-in for GitHub's API answers what each test tells it to. These rest on GitHub alone: that GitHub creates the label `cutter` when the run's token files the first issue with it; that it answers an empty list for a label that doesn't exist yet; that it gives `github-actions[bot]` as the author of an issue the run's token files; that it notifies nobody of an edited body; and that it links nothing inside code in a body or a title.
