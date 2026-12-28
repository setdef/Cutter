# frozen_string_literal: true

require "stringio"
require "cutter/homebrew/channel"
require "cutter/homebrew/taps"
require "cutter/recipes/job"
require "cutter/recipes/unchecked"
require "support/homebrew_run"
require "support/step_environment"

class HomebrewJobRun < HomebrewRun
  def self.of(tap, variables, input)
    out = StringIO.new
    StepEnvironment.open do |step|
      env = { **step, "CUTTER_RELEASES" => RELEASES, "CUTTER_APP_ID" => "1234", **tap.variables, **variables }
      status = status_of(env, input, out)
      new(status, out.string, "", File.read(env.fetch("GITHUB_STEP_SUMMARY")), "", tap.file(InvoiceFormula::PATH))
    end
  end

  def self.status_of(env, input, out)
    job = Cutter::Recipes::Job.new(Cutter::Homebrew::CHANNEL, env, input, [out, StringIO.new])
    job.status(env.fetch("CUTTER_TAP"), "homebrew-tap", opening(env.fetch("CUTTER_TAPS")))
  end

  def self.opening(folder)
    ->(repositories, &publish) { publish.call(Cutter::Homebrew::Taps.new(repositories, method(:check_of), folder)) }
  end

  def self.check_of(_tap) = Cutter::Recipes::Unchecked
end
