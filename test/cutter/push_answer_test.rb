# frozen_string_literal: true

require "test_helper"
require "cutter/push_answer"

class PushAnswerTest < Minitest::Test
  # The lines are git's, with --porcelain, as GitHub's runners printed them for
  # pushes made with a run's token.
  TO = "To https://github.com/acme/invoice.git\n"
  BEHIND_KNOWN = Cutter::PushAnswer.new("#{TO}!\tHEAD:refs/heads/trunk\t[rejected] (non-fast-forward)\nDone\n", false)
  BEHIND_UNKNOWN = Cutter::PushAnswer.new("#{TO}!\tHEAD:refs/heads/trunk\t[rejected] (fetch first)\nDone\n", false)
  REFUSED = Cutter::PushAnswer.new(
    "#{TO}!\tHEAD:refs/heads/trunk\t[remote rejected] (refusing to allow a GitHub App to create or update " \
    "workflow `.github/workflows/ci.yml` without `workflows` permission)\nDone\n", false
  )

  def test_reads_a_push_behind_a_commit_git_knows_as_a_lost_race
    assert_equal Cutter::PushAnswer::RACED, BEHIND_KNOWN.problem
  end

  def test_reads_a_push_behind_a_commit_git_lacks_as_a_lost_race
    assert_equal Cutter::PushAnswer::RACED, BEHIND_UNKNOWN.problem
  end

  def test_gives_githubs_reason_for_a_refusal
    assert_equal "GitHub refused the push to trunk: [remote rejected] (refusing to allow a GitHub App to create or " \
                 "update workflow `.github/workflows/ci.yml` without `workflows` permission)", REFUSED.problem
  end

  def test_says_a_rerun_helps_when_git_failed_without_a_refusal
    assert_equal "git push failed; run the release job again to record it", Cutter::PushAnswer.new("", false).problem
  end

  def test_finds_nothing_wrong_with_a_push_that_landed
    assert_nil Cutter::PushAnswer.new("#{TO} \tHEAD:refs/heads/trunk\tdc65091..6f5ef80\nDone\n", true).problem
  end
end
