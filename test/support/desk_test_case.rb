# frozen_string_literal: true

require "stringio"
require "cutter/issues"
require "cutter/issues/concern"
require "cutter/step"
require "support/fake_tracker"
require "support/step_environment"

class DeskTestCase < Minitest::Test
  RUN = "[Run 7](https://github.com/acme/invoice/actions/runs/7)"
  TRUNK = Cutter::Issues::Concern.new(key: "build-cop trunk", title: "Cutter's build cop leaves trunk red",
                                      happened: ["trunk: CI run 2 failed."], tried: "It reran the jobs.",
                                      todo: "Fix trunk.")

  def self.filed(concern) = FakeTracker::Filed.new(concern.title, concern.body(RUN))

  def self.open_for(number, concern)
    # An earlier run, 5, filed it.
    FakeTracker.issue(number, concern.body("[Run 5](x)"))
  end

  def initialize(name)
    super
    @out = StringIO.new
    @summary = nil
  end

  private

  attr_reader :out, :summary

  def settle(tracker, concerns, cleared = [])
    # The run would fail without issues.
    StepEnvironment.open do |env|
      status = Cutter::Issues::Desk.new(tracker, RUN, Cutter::Step.new(env, @out)).settle(concerns, cleared, 1)
      @summary = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
      status
    end
  end

  def filed(...) = self.class.filed(...)

  def open_for(...) = self.class.open_for(...)
end
