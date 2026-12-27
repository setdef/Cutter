# frozen_string_literal: true

require "stringio"
require "cutter/build_cop/command"
require "support/build_cop_test_case"
require "support/fake_app"
require "support/fake_tracker"
require "support/step_environment"

class BuildCopCommandTestCase < BuildCopTestCase
  # Seven past three on the afternoon of 2026-11-28 in UTC.
  NOW = Time.utc(2026, 11, 28, 15, 7, 0)
  INPUTS = { "CUTTER_CI_WORKFLOW" => "ci.yml", "CUTTER_BRANCHES" => "trunk release/*", "CUTTER_REVERT" => "false",
             "CUTTER_DAYS" => "3", "CUTTER_PER_PUSH_WORKFLOW" => "" }.freeze

  def initialize(name)
    super
    @out = StringIO.new
    @files = {}
  end

  private

  attr_reader :out

  def command(inputs = {})
    StepEnvironment.open(INPUTS.merge(inputs)) do |env|
      status = Cutter::BuildCop::Command.new(env, @out, NOW, tracker).run(github, clones, app, &hearing)
      @files = { output: File.read(env["GITHUB_OUTPUT"]), summary: File.read(env["GITHUB_STEP_SUMMARY"]) }
      status
    end
  end

  def hearing = ->(_turns, _step, _desk) { 0 }

  def app = @app ||= FakeApp.new(nil)

  def tracker = @tracker ||= FakeTracker.new

  def outputs = @files.fetch(:output)

  def summary = @files.fetch(:summary)
end
