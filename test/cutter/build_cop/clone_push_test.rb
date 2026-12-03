# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"

class BuildCopClonePushTest < CloneTestCase
  def test_says_the_branch_moved_when_a_push_came_first
    clone.revert(tip, MESSAGE)
    trunk.push({ "README.md" => "# Invoice, in CSV\n" }, "docs: say it reads CSV")

    assert_equal "trunk moved while the build cop reverted a commit on it; its next run decides again", clone.push.to_s
  end

  def test_says_git_failed_when_the_branch_is_gone
    clone.revert(tip, MESSAGE)
    FileUtils.rm_rf(trunk.url)

    assert_equal "git push failed; the build cop's next run decides again", clone.push.to_s
  end

  def test_fails_when_git_cant_revert_the_commit
    merge = merged

    failure = assert_raises(Cutter::GitFailure) { clone.revert(merge, MESSAGE) }
    assert_equal "git revert failed", failure.message
  end

  private

  def merged
    Dir.mktmpdir do |work|
      [["clone", "-q", trunk.url, work], ["-C", work, "checkout", "-q", "-b", "side", "HEAD~1"],
       ["-C", work, "commit", "-q", "--allow-empty", "-m", "side"], ["-C", work, "checkout", "-q", "trunk"],
       ["-C", work, "merge", "-q", "--no-ff", "-m", "Merge branch 'side'", "side"],
       ["-C", work, "push", "-q", "origin", "trunk"]].each { BareTrunk.git(*it) }
    end
    tip
  end
end
