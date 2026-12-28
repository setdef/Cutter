# frozen_string_literal: true

require "stringio"
require "cutter/build_cop/watch"
require "cutter/build_cop/watcher"
require "support/fake_timer"
require "support/fake_tracker"
require "support/fake_watch"
require "support/step_environment"

class WatcherTestCase < Minitest::Test
  NOW = Time.utc(2026, 12, 2, 7, 0, 0)
  CALLER = "acme/invoice/.github/workflows/build-cop.yml@refs/heads/trunk"
  INPUTS = { "CUTTER_CI_WORKFLOW" => "ci.yml", "CUTTER_PER_PUSH_WORKFLOW" => "", "CUTTER_BRANCHES" => "trunk release/*",
             "CUTTER_DAYS" => "3", "CUTTER_CALLER_WORKFLOW" => CALLER, "CUTTER_CALLER_REF" => "trunk" }.freeze
  AGAIN = [FakeWatch::Started.new("build-cop.yml", "trunk")].freeze

  def initialize(name)
    super
    @out = StringIO.new
    @summary = ""
  end

  private

  attr_reader :out, :summary

  def tracker = @tracker ||= FakeTracker.new

  def watch(github, inputs = {})
    StepEnvironment.open(INPUTS.merge(inputs)) do |env|
      timer = FakeTimer.new(Cutter::BuildCop::Watch::LIMIT)
      status = Cutter::BuildCop::Watcher.new(env, @out, NOW, tracker).run(github, timer)
      @summary = File.read(env["GITHUB_STEP_SUMMARY"])
      status
    end
  end
end
