# frozen_string_literal: true

require "support/child_ruby"
require "support/step_environment"

module SummarizedRun
  def self.of(exe, input, variables)
    # Runs the script of a workflow's step in a Ruby of its own, and gives its
    # exit status, what it wrote on standard output and standard error, and
    # its summary.
    StepEnvironment.open(variables) do |env|
      out, err, status = ChildRuby.capture(env, exe, stdin_data: input)
      [status.exitstatus, out, err, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end
end
