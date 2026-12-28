# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/watcher_test_case"

class BuildCopWatcherSettingsStopTest < WatcherTestCase
  PROBLEM = "Cutter can't use .config/cutter.yml at 4f2a9c1: build-cop.days is not a number above 0 and at most 400"
  # The summary shows a colon as text.
  SHOWN = PROBLEM.sub("4f2a9c1:", "4f2a9c1\\\\:")
  BAD = "build-cop: {days: 0}\n"

  def test_stops_for_a_file_it_cant_use_and_asks_for_nothing_else
    watched = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, settings: BAD)

    assert_equal [1, "::error::#{PROBLEM}\n", [], []], [watch(watched), out.string, watched.sinces, watched.starts]
  end

  def test_files_nothing_for_such_a_file_and_succeeds_since_the_build_cop_job_files_its_issue
    status = watch(FakeWatch.new(settings: BAD), "CUTTER_ISSUES" => "true")

    assert_equal [0, [], "#{SHOWN}\n"], [status, tracker.changes, summary]
  end

  def test_asks_for_no_file_without_a_token
    watched = TokenlessWatch.new(settings: BAD)
    watch(watched)

    assert_empty watched.read
  end

  def test_warns_and_succeeds_when_the_file_cant_be_read_this_time
    watched = FakeWatch.new(settings: Cutter::GitHub::Error.new("GitHub answered 502 to GET x"))

    assert_equal [0, "::warning::GitHub answered 502 to GET x; the build cop's schedule runs it again\n"],
                 [watch(watched), out.string]
  end

  def test_fails_when_the_file_is_refused_every_run
    error = Cutter::GitHub::Rejected.new("GitHub answered 403 to GET x", status: 403)

    assert_equal [1, "::error::GitHub answered 403 to GET x; a later run gets the same answer until you put your " \
                     "setup right\n"], [watch(FakeWatch.new(settings: error)), out.string]
  end
end
