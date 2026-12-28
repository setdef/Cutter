# frozen_string_literal: true

require "json"
require "support/step_environment"

# What came of a step that a test ran in its own process: the exit status, each
# output by its name, the summary, and what the prepare job left for the
# release job, or nil.
StepRun = Data.define(:status, :outputs, :summary, :note)

class StepRun
  def self.of(variables)
    StepEnvironment.open(variables) do |env|
      status = yield env
      outputs = File.read(env.fetch("GITHUB_OUTPUT")).lines(chomp: true).to_h { it.split("=", 2) }
      new(status, outputs, File.read(env.fetch("GITHUB_STEP_SUMMARY")), noted(env.fetch("CUTTER_PREPARED")))
    end
  end

  def self.noted(path) = (JSON.parse(File.read(path)) if File.exist?(path))
end
