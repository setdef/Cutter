# frozen_string_literal: true

require "stringio"
require "cutter/prepare_command"
require "support/step_run"

# What the prepare job of a run finds: GitHub, a checkout of the branch, the
# project's record-command, and the repository's issues.
PrepareScene = Struct.new(:github, :checkout, :command, :tracker)

class PrepareScene
  # Ten past one in the morning in UTC+05:00, which is the evening before in
  # UTC.
  NOW = Time.new(2026, 11, 28, 1, 10, 0, "+05:00")

  def run(variables)
    StepRun.of(variables) do |env|
      Cutter::PrepareCommand.new(env, StringIO.new, tracker, NOW).run(github, method(:checkout_of), command)
    end
  end

  def checkout_of(_branch) = checkout
end
