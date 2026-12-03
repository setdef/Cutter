# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/watcher_test_case"

class BuildCopWatcherRejectedTest < WatcherTestCase
  MESSAGE = "GitHub answered 422 to POST x"
  SAME = "#{MESSAGE}; a later run gets the same answer until you put your setup right".freeze

  def test_fails_when_github_rejects_the_start_of_the_build_cop_for_want_of_a_trigger
    github = rejecting(:start_workflow, FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 }))

    assert_equal [1, "::error::#{SAME}\n"], [watch(github), out.string]
  end

  def test_fails_when_github_rejects_the_list_of_the_runs_it_watches
    github = rejecting(:started, FakeWatch.new({}))

    assert_equal [1, "::error::#{SAME}\n"], [watch(github), out.string]
  end

  def test_says_in_the_summary_that_a_later_run_gets_the_same_answer
    watch(rejecting(:started, FakeWatch.new({})))

    assert_equal "#{SAME}\n", summary
  end

  private

  def rejecting(request, github)
    error = Cutter::GitHub::Rejected.new(MESSAGE, status: 422)
    github.define_singleton_method(request) { |*| raise error }
    github
  end
end
