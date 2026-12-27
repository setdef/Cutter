# frozen_string_literal: true

require "test_helper"
require "cutter/git"
require "support/cut_run_test_case"

class CutCommandFailureTest < CutRunTestCase
  def test_warns_and_gives_no_commit_when_github_fails
    fail_at(:create_commit, Cutter::GitHub::Error.answered("POST /repos/acme/invoice/git/trees", 502))

    assert_uncut "GitHub answered 502 to POST /repos/acme/invoice/git/trees"
  end

  def test_warns_and_gives_no_commit_when_git_fails
    fail_at(:branch, Cutter::GitFailure.new("git fetch failed"))

    assert_uncut "git fetch failed"
  end

  private

  def fail_at(request, error)
    github.define_singleton_method(request) { |*| raise error }
    cut
  end

  def assert_uncut(cause)
    assert_equal [0, "", nil], [ran.status, ran.commit, ran.recorded.fetch("cut")]
    assert_includes out.string, "::warning::#{cause}; the build carries no new version"
  end
end
