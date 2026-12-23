# frozen_string_literal: true

require "test_helper"
require "support/changelog_clone_test_case"

class BuildCopCloneConflictTest < ChangelogCloneTestCase
  def test_says_where_a_revert_conflicts_and_commits_nothing
    culprit = tip
    trunk.push({ "lib/invoice.rb" => "csv = :maybe\n" }, "feat: writes CSV sometimes")
    conflicts = clone.revert(culprit, MESSAGE)

    assert_equal [["lib/invoice.rb"], "feat: writes CSV sometimes"], [conflicts, log_of_clone.first]
  end

  def test_reports_a_commit_whose_entry_a_later_commit_reworded
    change({ PATH => list("Old") })
    culprit = change({ PATH => list("Old", "Culprit") })
    change({ PATH => list("Old", "Culprit, reworded") })

    assert_reported culprit, [PATH]
  end

  def test_reports_a_commit_when_another_file_conflicts_otherwise
    change({ PATH => list("Old") })
    culprit = change({ PATH => list("Old", "Culprit"), "lib/invoice.rb" => "csv = 1\n" })
    change({ PATH => list("Old", "Culprit", "Later"), "lib/invoice.rb" => "csv = 2\n" })

    assert_reported culprit, [PATH, "lib/invoice.rb"]
  end

  def test_reports_a_commit_that_made_a_file_a_later_commit_added_to
    culprit = change({ "docs/pins.md" => "a\n" })
    change({ "docs/pins.md" => "a\nb\n" })

    assert_reported culprit, ["docs/pins.md"]
  end

  private

  def assert_reported(commit, paths)
    assert_equal [paths, tip], [revert_and_push(commit), tip]
  end

  def log_of_clone
    folder = Dir.glob(File.join(root, "clone*")).first
    BareTrunk.git("-C", folder, "log", "--format=%s").lines(chomp: true)
  end
end
