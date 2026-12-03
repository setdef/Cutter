# frozen_string_literal: true

require_relative "app_notice"
require_relative "line_outcome"
require_relative "line_start"
require_relative "unpushed_line"

module Cutter
  class LinePush
    def self.for(line, clone, carrier)
      tip = line.tip
      # GitHub refuses the run's token a ref at a commit whose workflow files
      # differ from the default branch's.
      differ = carrier.github.workflows_differ?(tip) || clone.workflows_changed?(tip)
      (differ ? AppPush : LinePush).new(line, clone, carrier)
    end

    def initialize(line, clone, carrier)
      @line = line
      @clone = clone
      @carrier = carrier
    end

    def outcome(tried)
      said = tried.said
      problem = unpushed
      return UnpushedLine.new(@line, said, problem).outcome if problem

      landed("#{said}Carried #{tried} onto #{@line} in #{@clone.tip[0, 7]}")
    end

    private

    # @dynamic line, clone
    attr_reader :line, :clone

    def github = @carrier.github

    def answer = @clone.push

    def unpushed
      answer.unpushed("#{@line} moved while Cutter carried fixes onto it; a later run carries them",
                      "git push failed; a later run carries the fixes onto #{@line}")
    end

    def landed(done)
      # GitHub starts no workflow for a push made with the run's token.
      LineStart.new(@line, @carrier).outcome(done)
    end
  end

  class AppPush < LinePush
    def outcome(tried)
      problem = missing
      problem ? AppNotice.new(line, "#{tried.said}#{problem}", :carry) : super
    end

    private

    def answer = clone.push_with(github.app_credentials)

    def missing
      return github.app_problem if github.app?

      "The workflow files of #{line} differ from the default branch's, and GitHub refuses the run's token a " \
        "push there, so Cutter carried nothing: give the release workflow a GitHub App."
    end

    def landed(done)
      # GitHub starts the workflows that run on a push for a push made with
      # the App's token.
      LineOutcome.new(line, "#{done}.")
    end
  end
end
