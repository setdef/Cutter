# frozen_string_literal: true

require "stringio"
require "cutter/step"
require "support/step_environment"

module WrittenStep
  def self.of
    # What a step writes on standard output, and in the summary.
    out = StringIO.new
    StepEnvironment.open do |env|
      yield Cutter::Step.new(env, out)
      [out.string, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end
end
