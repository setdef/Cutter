# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/watcher_test_case"

class BuildCopWatcherPersistenceTest < WatcherTestCase
  UNAVAILABLE = Cutter::GitHub::Error.new("GitHub answered 503 to GET x", status: 503)

  def initialize(name)
    super
    @github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 })
  end

  def test_keeps_following_a_run_through_a_5xx_answer
    fail_first(:ended?)

    assert_equal [0, AGAIN, "The run [7](https://example.test/runs/7) ended, so the build cop started " \
                            "build-cop.yml on trunk again.\n"], [watch(@github), @github.starts, summary]
  end

  def test_starts_the_build_cop_at_the_limit_when_every_look_gets_a_5xx_answer
    fail_first(:ended?, times: Float::INFINITY)

    assert_equal [0, AGAIN], [watch(@github), @github.starts]
  end

  def test_leaves_the_run_to_the_schedule_when_a_look_gets_an_answer_that_stays
    fail_first(:ended?, Cutter::GitHub::Error.new("GitHub answered 404 to GET x", status: 404))
    watch(@github)

    assert_equal [[], "GitHub answered 404 to GET x; the build cop's schedule runs it again\n"],
                 [@github.starts, summary]
  end

  def test_asks_again_for_the_runs_after_a_5xx_answer
    fail_first(:started)

    assert_equal [0, AGAIN], [watch(@github), @github.starts]
  end

  def test_asks_again_for_the_settings_file_after_a_5xx_answer
    fail_first(:file)

    assert_equal [0, AGAIN], [watch(@github, "GITHUB_SHA" => "a" * 40), @github.starts]
  end

  def test_starts_the_build_cop_again_after_a_5xx_answer_to_its_start
    fail_first(:start_workflow)

    assert_equal [0, AGAIN], [watch(@github), @github.starts]
  end

  private

  def fail_first(request, error = UNAVAILABLE, times: 1)
    failures = 0
    @github.define_singleton_method(request) do |*arguments|
      raise error if (failures += 1) <= times

      super(*arguments)
    end
  end
end
