# Backports

After a release from trunk, Cutter cherry-picks the fixes in it onto branches for older versions, and releases those too. The steps for a person are in [Release a fix for an older version](../how-to/patch-release.md).

## What counts as a fix

A commit on trunk that adds entries under `### Fixed` or `### Security`, and under no other heading, with none marked `**Breaking:**`. One that adds entries under `### Security` alone is a security fix.

A commit that trunk has reverted isn't a fix.

## Which versions take fixes

By default, from 1.0 on:

| Fix | Goes to |
| - | - |
| Under `### Fixed` | The newest minor version below trunk's |
| Under `### Security` | The newest minor version of each of the two newest major versions |

With trunk at 2.3, and 2.2, 2.1, and 1.4 before it, a fix goes to 2.2, and a security fix to 2.2 and 1.4.

`backports` in [`.config/cutter.yml`](settings.md) changes that:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed:
    - newest-minors: 1
  security:
    - newest-majors: 2
    - released-within-days: 365
  end-of-life:
    release/1.0: "2027-06-30"
  before-1.0: false
```
<!-- SPDX-SnippetEnd -->

| Key | What it is |
| - | - |
| `fixed`, `security` | A list of rules for each kind of fix. A version takes the fix when any rule covers it. A list you give replaces the default for that kind, and `[]` sends such fixes nowhere. |
| `end-of-life` | The last day on which a version takes fixes, by its branch, in UTC, in quotes |
| `before-1.0` | `true` has versions below 1.0.0 take fixes, by the same rules. The default is `false`. |

| Rule | The versions it covers |
| - | - |
| `newest-minors: N` | The newest N minor versions below trunk's |
| `newest-majors: N` | The newest minor version of each of the newest N major versions |
| `released-within-days: N` | Each minor version whose first release is at most N days old |

A version needs a tag to take fixes.

## What Cutter does

1. Once a release from trunk is out, it finds the fixes that each of these versions lacks, up to that release. It takes a fix for present when a commit on the branch has the line `(cherry picked from commit SHA)`.
2. It cherry-picks them onto the version's branch, such as `release/1.1`, or `invoice/release/1.1` for a package. If there is no branch, it makes one at the version's newest tag.
3. It starts your workflow there. The workflow is the branch's own, so it pins the release of Cutter that the tag did.
4. The run releases the fix as any run does: `prepare` makes a commit with the version number and the dated heading, your tests run, and `release` tags it.
5. It copies the dated section to trunk's changelog, in a commit of its own, `chore: record v1.0.1 in the changelog`. Trunk's `## [Unreleased]` stays as it is.

A release branch releases fixes alone. If its changelog lists more than fixes, such as an entry under `### Added` from 1.0 on, Cutter releases nothing from it.

## When a fix doesn't get there

| What happened | What Cutter does |
| - | - |
| The cherry-pick conflicts, in more than the changelog | Leaves the fix out, goes on with the others, and files an issue |
| The branch's changelog can't take the fix's entry | The same |
| The tests fail with the fix | The [build cop](build-cop.md) reverts it, and Cutter doesn't bring it back |
| The branch was red already | Waits, and files an issue. The next green run there takes every fix it lacks. |
| GitHub refuses the push, for a workflow file | Files an issue: [A GitHub App](github-app.md) |

To keep a fix off a version for good, cherry-pick it there with `git cherry-pick -x`, and revert it.
