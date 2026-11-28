# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"

class BuildCopCloneConflictTest < CloneTestCase
  def test_says_where_a_revert_conflicts_and_commits_nothing
    culprit = tip
    trunk.push({ "lib/invoice.rb" => "csv = :maybe\n" }, "feat: writes CSV sometimes")
    conflicts = clone.revert(culprit, MESSAGE)

    assert_equal [["lib/invoice.rb"], "feat: writes CSV sometimes"], [conflicts, log_of_clone.first]
  end

  private

  def log_of_clone
    folder = Dir.glob(File.join(root, "clone*")).first
    BareTrunk.git("-C", folder, "log", "--format=%s").lines(chomp: true)
  end
end
