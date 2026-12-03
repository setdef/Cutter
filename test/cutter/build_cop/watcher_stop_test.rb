# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/watcher_test_case"

class BuildCopWatcherStopTest < WatcherTestCase
  def test_stops_without_a_token
    assert_equal [1, "::error::the build cop's watch got no GitHub token on standard input\n"],
                 [watch(TokenlessWatch.new), out.string]
  end

  def test_stops_on_a_days_input_that_is_no_number
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] })

    assert_equal [1, []], [watch(github, "CUTTER_DAYS" => "many"), github.starts]
  end

  def test_warns_and_succeeds_when_github_refuses_to_start_the_build_cop
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 })
    github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Error, "GitHub answered 422 to POST x" }

    assert_equal [0, "::warning::GitHub answered 422 to POST x; the build cop's schedule runs it again\n"],
                 [watch(github), out.string]
  end

  def test_says_in_the_summary_what_the_schedule_does_when_github_fails
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 })
    github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Error, "GitHub answered 422 to POST x" }
    watch(github)

    assert_equal "GitHub answered 422 to POST x; the build cop's schedule runs it again\n", summary
  end

  def test_warns_and_succeeds_when_github_fails_to_list_the_runs
    github = FakeWatch.new({})
    github.define_singleton_method(:started) { |*| raise Cutter::GitHub::Error, "GitHub answered 502 to GET x" }

    assert_equal [0, "::warning::GitHub answered 502 to GET x; the build cop's schedule runs it again\n"],
                 [watch(github), out.string]
  end
end
