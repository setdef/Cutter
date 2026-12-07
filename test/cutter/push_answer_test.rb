# frozen_string_literal: true

require "test_helper"
require "cutter/push_answer"

class PushAnswerTest < Minitest::Test
  # The lines are git's, with --porcelain, as GitHub's runners printed them for
  # pushes made with a run's token.
  TO = "To https://github.com/acme/invoice.git\n"
  BEHIND_KNOWN = Cutter::PushAnswer.new("#{TO}!\tHEAD:refs/heads/trunk\t[rejected] (non-fast-forward)\nDone\n",
                                        false, "trunk")
  BEHIND_UNKNOWN = Cutter::PushAnswer.new("#{TO}!\tHEAD:refs/heads/trunk\t[rejected] (fetch first)\nDone\n", false,
                                          "trunk")
  REFUSED = Cutter::PushAnswer.new(
    "#{TO}!\tHEAD:refs/heads/trunk\t[remote rejected] (refusing to allow a GitHub App to create or update " \
    "workflow `.github/workflows/ci.yml` without `workflows` permission)\nDone\n", false, "trunk"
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

  def test_names_the_branch_github_refused_the_push_to
    refused = Cutter::PushAnswer.new("!\tHEAD:refs/heads/release/1.0\t[remote rejected] (declined)\n", false,
                                     "release/1.0")

    assert_equal "GitHub refused the push to release/1.0: [remote rejected] (declined)", refused.problem
  end

  def test_says_a_later_run_helps_when_git_failed_without_a_refusal
    assert_equal "git push failed; a later run of the release job records it",
                 Cutter::PushAnswer.new("", false, "trunk").problem
  end

  def test_finds_nothing_wrong_with_a_push_that_landed
    assert_nil Cutter::PushAnswer.new("#{TO} \tHEAD:refs/heads/trunk\tdc65091..6f5ef80\nDone\n", true, "trunk").problem
  end

  # git 2.54.0's words on standard error for a push that a server refused with each status. For 401 and 404
  # they come from the request that asks which refs the server has, and hold no curl line, so no status.
  REFUSED_WITH = {
    401 => "fatal: Authentication failed for 'https://github.com/acme/invoice.git/'\n",
    403 => "fatal: unable to access 'https://github.com/acme/invoice.git/': The requested URL returned error: 403\n",
    404 => "fatal: repository 'https://github.com/acme/invoice.git/' not found\n"
  }.freeze

  def test_finds_a_push_denied_by_the_status_githubs_answer_gave
    denials = REFUSED_WITH.transform_values { Cutter::PushAnswer.new("", false, "trunk", it).denied }

    assert_equal REFUSED_WITH.keys.to_h { [it, "GitHub answered #{it} to the push to trunk"] }, denials
  end

  def test_finds_a_denial_in_the_request_that_follows_the_first
    err = "error: RPC failed; HTTP 403 curl 22 The requested URL returned error: 403\n" \
          "send-pack: unexpected disconnect while reading sideband packet\n"

    assert_equal "GitHub answered 403 to the push to trunk", Cutter::PushAnswer.new("", false, "trunk", err).denied
  end

  def test_finds_no_denial_in_a_line_a_remote_wrote
    err = "remote: #{REFUSED_WITH.fetch(401)}"

    assert_nil Cutter::PushAnswer.new("", false, "trunk", err).denied
  end

  def test_finds_no_denial_in_a_server_error_or_in_a_push_that_landed
    answers = [Cutter::PushAnswer.new("", false, "trunk", "The requested URL returned error: 502\n"),
               Cutter::PushAnswer.new("", true, "trunk", "The requested URL returned error: 403\n")]

    assert_equal [nil, nil], answers.map(&:denied)
  end

  def test_leaves_the_releases_reading_of_a_denied_push_as_a_failure_a_later_run_decides_again
    err = "The requested URL returned error: 403\n"

    assert_equal "git push failed; a later run of the release job records it",
                 Cutter::PushAnswer.new("", false, "trunk", err).problem
  end
end
