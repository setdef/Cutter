# frozen_string_literal: true

require "support/clone_test_case"

class ChangelogCloneTestCase < CloneTestCase
  PATH = "CHANGELOG.md"
  HEAD = "# Changelog\n\n## [Unreleased]\n\n### Changed\n\n"
  FOOT = "\n## [0.1.0]\n\n- Reads CSV.\n"

  private

  def list(*entries) = [HEAD, *entries.map { "- #{it}\n" }, FOOT].join

  def change(files, message = "feat: change things") = trunk.push(files, message).then { tip }

  def entry_with_one_below
    change({ PATH => list("Old") })
    change({ PATH => list("Old", "Culprit") }).tap { change({ PATH => list("Old", "Culprit", "Later") }) }
  end

  def revert_and_push(commit)
    conflicts = clone.revert(commit, reverting(commit))
    clone.push if conflicts.empty?
    conflicts
  end

  def reverting(commit) = "revert: feat: change things\n\nThis reverts commit #{commit}.\n"
end
