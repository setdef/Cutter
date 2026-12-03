# The design of Cutter's issues

This page is for the people who change how Cutter files issues. When a run of the build cop or the release workflow leaves work undone that no later run does by itself, Cutter files an issue in the calling repository, so that a person hears of it without opening the run ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60), after [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)). This page explains how the issues' parts fit, why they are shaped as they are, their traps, and what they deliberately leave undone. Which runs file an issue is in each workflow's design: [the build cop's](build-cop.md) and [the release workflow's](release.md). Both rest on [ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)'s rule that the build cop keeps no state between runs, which the issues keep for the release workflow too, and on [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md): Cutter's Ruby, with the standard library alone. The contract of each class is in its doc comments in `sig/cutter/issues.rbs` and `sig/cutter/github.rbs`.

## The parts

| Part | Where | What it holds |
| - | - | - |
| The concern | `Issues::Concern` | One problem a run left for a person: the problem's key, the same while it lasts, a title, and an `Account` of what happened, what Cutter tried, and what to do. |
| The desk | `Issues::Desk`, `Issues::Unfiled` | Files, updates, and closes issues for one run, and gives the run's exit status. |
| The port | `Issues::_Tracker` | The issues of one repository, as Cutter asks them: Cutter's open issues, and filing, editing, and closing one. |
| The adapter | `GitHub::IssueTracker`, `GitHub::ListedIssue` | The port over GitHub's API for issues, with the run's token. |

A workflow's deciding code turns what its run left undone into concerns, and lists the keys of the problems it found gone. It hands both to the desk with the exit status the run would have without issues, and the desk answers the run's status. The desk holds the one copy of how an issue is found, written, and closed, and it asks GitHub only through the port, so both workflows file the same way, and neither's port grows a method of the other's. `Issues.desk` gives a `Desk` while the step's environment holds `CUTTER_ISSUES` of `true`, as each step of both workflows sets it, and `Issues::NOBODY`, an `Unfiled`, otherwise: it files nothing, asks GitHub nothing, and returns the status it was given, so a run with issues off behaves exactly as before.

## Finding an issue with no state

A run finds the issue for a problem from GitHub's answers alone. Each issue Cutter files carries the label `cutter`, and its body starts with a line `<!-- cutter-issue KEY -->`, an HTML comment that GitHub shows on no page, where KEY is the problem's key, such as `build-cop trunk` for a red `trunk`, percent-encoded. A run lists the repository's open issues with the label once, keeps those whose author is `github-actions[bot]`, the author GitHub gives what the run's token creates, and whose body starts with such a line, and leaves out pull requests, which GitHub lists among the issues. `Listing#about` finds the one for a key.

One issue stands for one problem while it is open. The desk edits the body of the open issue for a concern's key, and files a new one only when no open issue has that key. A closed issue isn't listed, so a problem that comes back after its issue was closed gets a new issue.

### The options weighed

Each is judged against the requirement, one issue per problem, found by a later run with no state ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60), [ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)), and against cost: a run of the build cop makes a few dozen requests, of the 1,000 an hour GitHub allows a repository's run tokens.

- **A label that narrows the list, and a marker in the body that holds the problem's key,** chosen. The list costs one request for each 100 open issues with the label, which is one request for nearly every repository, and every concern of the run is found in it. A person doesn't see the marker, and has no reason to edit it.
- **The title as the problem's key.** It lost because a person may retitle an issue, and the next run would then file another for the same problem.
- **The marker alone, searched for in every open issue.** It lost because a repository's open issues can run to thousands, a request for each 100, in every run.
- **GitHub's search for issues, by the marker's text.** It lost because GitHub's docs give the search endpoints stricter rate limits than the rest of the API, and say nothing of how soon a search finds an issue just filed, so a run soon after another could miss the issue the first filed, and file a second.
- **The `creator` filter of GitHub's list of issues, with the author `github-actions[bot]`, in place of the label.** It lost because GitHub's docs say only that it takes "The user that created the issue", and say nothing of a bot's name, so the filter rests on what no doc gives; the label rests on the list's documented `labels` filter.
- **The author checked on each listed issue,** chosen, beside the label. Anyone who may push can put the label on an issue, and a run would otherwise update or close a person's issue whose body starts with a marker's line.
- **The key percent-encoded,** chosen, since a key holds a name from the calling repository, such as a branch's, and `-->` in a branch's name would end the comment.

## What an issue says

An issue's body says what happened, what Cutter tried, and what to do, and links the run that last wrote it. What happened is the run's messages, as plain text in a fenced code block. What Cutter tried and what to do are Markdown that each workflow writes.

The title holds the name of the problem's branch or tag, which is also a name from the calling repository, so the title shows it as a code span, as the body shows it in code. A name outside code could mention a person or refer to another issue.

The body is public, in the calling repository, and its readers include people with no access to the run's log. It holds the run's messages, which hold no token, no key, and no body of GitHub's answers, by the rules in [the build cop's design](build-cop.md#the-github-app) and [the release workflow's](release.md#the-checks), and nothing else of the run.

### The options weighed

- **The messages in a code block,** chosen. GitHub shows code as text, with no mention or reference linked, so a name from the calling repository, such as a file's path `packages/@acme/a.js` or a job's name with `#12` in it, mentions nobody and refers to no other issue; [Traps](#traps) lists it among what only a real run can show. `Literal` fences the block with more backticks than any run of them in the text, so nothing in it ends the block.
- **The messages as Markdown, with each name escaped as the build cop's summary escapes it.** It lost because a backslash is an escape of Markdown's, and no doc says whether GitHub looks for mentions and references before Markdown reads the escapes or after, where code keeps every name as text either way. GitHub notifies the person whose login follows the `@` of a mention in an issue, and no run of Cutter's may notify anyone.
- **A link to the run alone.** It lost because the issue would then say nothing a person can act on without opening the run, which is what the issue exists to spare them.
- **The edit of the body for each run while the problem lasts,** chosen, so that the body links the newest run and says what it found. A comment for each run lost because GitHub would notify each subscriber of every comment, twice an hour for the build cop's schedule.
- **Closing with a line added to the body, in the request that closes,** chosen: one request. A comment as well lost: it costs a request for what the line says.

## When the run fails

A run that files an issue for each problem it left succeeds, since the issue is how a person hears of it ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)). A run that can't file one fails, so that the problem isn't lost. Its error says to grant `issues: write` and to turn issues on only when GitHub answers that the token may not use the repository's issues, or that they are turned off: a 401, 403, 404, or 410 that isn't a rate limit. Any other failure, such as a 5xx or no answer, gets GitHub's message alone, since an outage is no cause for a change of setup. `Desk#settle` returns 0 when it has filed or kept open an issue for each concern, and 1 when listing or filing failed. A failed edit only warns, since the open issue tells a person still, and so does a failed close, since a later run closes it. A run with nothing to file that can't list its issues warns, since it had only issues to close.

The desk returns 0 for a run whose concerns it filed, whatever status it was given, because a workflow hands it every cause of a failed run as a concern. `Unfiled` returns the status it was given, so the status a workflow computes for its run without issues is the one it has always had.

### The options weighed

- **A desk that returns the exit status,** chosen. A workflow computes its status as before and hands it over, so turning issues off is one object, and no workflow tests a flag.
- **A desk that answers whether it told a person, as a boolean, and each workflow choosing the status.** It lost because each workflow would hold the same choice, and a method that files and closes would read as a question.
- **A run that fails as well as filing.** It lost to the requirement: a red run reaches nobody who doesn't open it, and a person would then hear of the problem twice.
- **The advice for a 401, 403, 404, or 410 that isn't a rate limit,** chosen, as `GitHub::Error.access_refused?` finds. GitHub gives a request to file an issue 403, 404, and 410 for issues turned off, and a request to list issues 404, so those are answers that name the token or the repository. A 401 is a token GitHub doesn't accept, which `GitHub::Denied` counts as a refusal too. The method asks `repeats?` as well, so the 403 that GitHub gives a rate limit, which `GitHub::Limited` marks, gets no advice: it clears with time.
- **The advice for every 4xx that repeats.** It lost because a 422 says the request is invalid, which no permission or setting puts right, and the advice would send a person to settings that aren't the cause.
- **The advice for every failure, as before.** It lost because a 5xx, a timeout, and a rate limit clear with time, and the advice sent a person to change a setup that was right.

## The facts it rests on

- GitHub's list of a repository's issues, `GET /repos/{owner}/{repo}/issues`, lists "both issues and pull requests", a pull request with a `pull_request` key, takes `state`, whose default is `open`, and `labels`, "A list of comma separated label names", and pages of up to 100. `POST /repos/{owner}/{repo}/issues` takes `title`, `body`, and `labels`, and answers `201`; "Only users with push access can set labels for new issues. Labels are silently dropped otherwise." If issues are disabled in the repository, "the API returns a `410 Gone` status", and "Creating content too quickly using this endpoint may result in secondary rate limiting". `PATCH /repos/{owner}/{repo}/issues/{issue_number}` takes `body`, `state`, and `state_reason` (all from GitHub's OpenAPI description of its REST API, `descriptions/api.github.com/api.github.com.json` in github/rest-api-description, read on 2026-12-02).
- GitHub's description of its REST API gives the request to file an issue the answers 201, 400, 403, 404, 410, 422, and 503, the request to edit one 200, 301, 403, 404, 410, 422, and 503, and the list of a repository's issues 200, 301, 404, and 422, and none of them a 401 (`descriptions/api.github.com/api.github.com.json` in github/rest-api-description, read on 2026-12-03).
- GitHub allows a token no more than 80 requests a minute, and 500 an hour, that create content, as part of its secondary rate limits ([Rate limits for the REST API](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api), read on 2026-12-02 from its source in github/docs). A run of Cutter files at most a few issues.

## Traps

- **The label.** A person who removes the label `cutter` from an issue, or edits its first line, hides it from Cutter, which then files another for the same problem.
- **A secondary rate limit that reads as a refusal.** GitHub may answer a secondary rate limit with a 403 that has neither `retry-after` nor an `x-ratelimit-remaining` of 0, and Cutter can't tell such a 403 from a refusal of the caller's setup. A request of the build cop's that asks for `GitHub::Rejected` then files the `build-cop setup` issue, and the next run of the build cop that gets past the request closes it. A 429 is never read as a refusal, since it asks for another try. The request that files an issue creates content, which GitHub limits more tightly than a read, so the desk meets the same 403: its error then advises granting `issues: write` and turning issues on, which puts right nothing, and the run fails as it would for any failed filing.
- **`release stable` after a move by hand.** When a person moves `stable` to the highest release, the `release stable` issue stays open until the record step of a release looks at `stable` again. A run for a branch finds nothing lagging, goes to no record step, and so closes nothing.
- **A watch with no run to watch leaves its issue open.** The `build-cop watch` issue reports a start of the build cop that GitHub refused, and a watch that finds no run to watch starts nothing, so only a later watch that starts the build cop closes it ([The options weighed](build-cop.md#issues-for-a-person)).
- **Only the author `github-actions[bot]`.** An issue that anything but a run's token filed is never Cutter's, whatever its label and body.
- **Two runs at once can file two issues for one problem.** Each run lists the open issues and then files, with nothing between that stops another run from doing the same. The release workflow's record steps of a run for a branch and a run for its tag can overlap, since their concurrency groups differ, and the build cop's runs queue in one group, so only the release workflow can file twice. A later run updates the first issue it finds, and closes every issue of a problem it finds gone, so the second issue lasts only while the problem does.
- **A closed issue stays closed.** A problem that comes back gets a new issue, and the old one keeps its history.
- **What only a real run on GitHub can show.** Cutter's tests prove what the stand-in for GitHub's API can show; these rest on GitHub alone: that GitHub creates the label `cutter` when the run's token files the first issue with it, as GitHub's docs don't say, and doesn't drop it from an issue that a token with `issues: write` and `contents: write` files; that the list answers a label that doesn't exist yet with no issues; that GitHub gives `github-actions[bot]` as the `user` of an issue the run's token files; that GitHub notifies nobody of an edit of the body; that GitHub links no mention or reference in a fenced code block, or in a code span of an issue's title; and that a caller whose job grants no `issues: write` gets a run that stops before the release job starts, since that job asks for it, while the build cop's jobs, which ask for nothing, start and fail only when they have an issue to file.

## What it doesn't do

- It keeps no state between runs: GitHub's open issues with the label are the whole record.
- It never comments, assigns, or mentions anyone, and links nothing in the calling repository but the run.
- It never reopens an issue, and never closes an issue whose problem no run looked at.
