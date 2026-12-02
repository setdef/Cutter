# frozen_string_literal: true

require "test_helper"
require "support/watcher_test_case"

class BuildCopWatcherRefTest < WatcherTestCase
  def test_starts_the_build_cop_again_on_the_ref_of_its_own_run
    github = FakeWatch.new({ "ci.yml" => [FakeWatch.run(7)] }, ends: { 7 => 1 })
    watch(github, "CUTTER_CALLER_REF" => "release/1.0")

    assert_equal [FakeWatch::Started.new("build-cop.yml", "release/1.0")], github.starts
  end
end
