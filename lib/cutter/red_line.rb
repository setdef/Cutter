# frozen_string_literal: true

require_relative "issues/concern"
require_relative "line_outcome"

module Cutter
  class RedLine
    # The line that `git cherry-pick -x` adds to a commit's message.
    PICKED = /^\(cherry picked from commit (\h{40})\)$/

    def initialize(line, released, carrier)
      @line = line
      @commits = carrier.github.commits(released.commit, line.branch)
    end

    def outcome
      return broken if @commits.empty?

      tip = @commits.fetch(-1)
      return waiting(tip) if tip.message.match?(PICKED)

      reverts_carried?(tip) ? reverted : broken
    end

    private

    def reverts_carried?(tip) = @commits.any? { tip.names?(it) && it.message.match?(PICKED) }

    def key = "carry #{@line}"

    def failed = "The CI run on #{@line.short}, the tip of #{@line}, failed."

    def reverted
      # The build cop's revert of a fix that failed there puts the line back
      # as it was, and its CI run tells whether it passes.
      LineNotice.new(@line, "#{failed} Its tip reverts a fix Cutter carried, so Cutter carries no fix there " \
                            "until a run on it passes.")
    end

    def waiting(tip)
      summary = "#{failed} Its tip is #{tip.subject}, a fix Cutter carried, which waits for the build cop to " \
                "revert it, so Cutter carries no other fix there until then."
      LineWarning.new(@line, summary, Issues::Concern.new(
                                        key:, title: "#{@line} waits for a revert of a fix",
                                        happened: [summary], tried: "Cutter carried no other fix onto #{@line}.",
                                        todo: "Have the build cop guard `#{@line}` with `revert: true`, which " \
                                              "reverts the fix there, or revert it with `git revert`. The revert " \
                                              "keeps the fix's `(cherry picked from commit SHA)` line on the " \
                                              "branch, so Cutter doesn't carry that fix there again."
                                      ))
    end

    def broken
      summary = "#{failed} Cutter carries no fix onto #{@line} until a run on its tip passes."
      LineWarning.new(@line, summary, Issues::Concern.new(
                                        key:, title: "#{@line} is red, and fixes wait for it",
                                        happened: [summary], tried: "Cutter carried no fix onto #{@line}, and " \
                                                                    "started no CI run there.",
                                        todo: "Put `#{@line}` right with a commit of your own. Once a CI run on " \
                                              "its tip passes, Cutter carries every fix it lacks, in order. If " \
                                              "nobody uses that version any more, delete the branch, which " \
                                              "retires the line."
                                      ))
    end
  end
end
