# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "hold"
require_relative "per_push_workflow"
require_relative "release_concerns"

module Cutter
  class VersionSaid
    def initialize(writes, env)
      @writes = writes
      @env = env
    end

    def to_s = @writes.join("; ")

    def unreleased = "Cutter doesn't release #{tags} from #{@env.fetch('GITHUB_SHA')[0, 7]}"

    def branch = @env.fetch("GITHUB_REF_NAME")

    def workflow = CallerWorkflow.file(@env)

    def per_push(github) = PerPushWorkflow.of(@env, github)

    def tags = @writes.map(&:tag).join(", ")

    def wrote(commit) = "#{self}, so #{unreleased}: it wrote #{tags} into them in #{commit} on #{branch}"

    def untested(tip)
      "#{self}, but #{tip}, the tip of #{branch}, states it, with no run of #{workflow}, so #{unreleased}"
    end

    def left(why, level, next_step) = Hold.new("#{self}, and #{why}, so #{unreleased}: #{next_step}", level)

    def stopped(problem)
      # No later run gets past what GitHub refused, or a file that is gone,
      # by itself, so a person hears of it.
      message = "#{self}, and #{problem}, so #{unreleased}"
      Hold.new(message, :warning, concerns: @writes.map { ReleaseConcerns.release(it.tag, message) })
    end
  end
end
