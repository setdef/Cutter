# frozen_string_literal: true

require_relative "app_notice"
require_relative "github/error"
require_relative "line_outcome"
require_relative "line_push"

module Cutter
  class AppPush < LinePush
    def initialize(line, clone, carrier, refusal)
      super(line, clone, carrier)
      @refusal = refusal
    end

    def outcome(tried)
      problem = missing
      return AppNotice.new(line, "#{tried.said}#{problem}") if problem

      # GitHub starts the workflows that run on a push for a push made with
      # the App's token.
      settled(tried, refused) { LineOutcome.new(line, "#{it}.") }
    end

    private

    def github = carrier.github

    def refused
      clone.push_with(github.app_credentials).unpushed_or_denied(:raced, :failed)
    rescue GitHub::Error
      # GitHub refuses a token that can't be minted in every run.
      GitHub::Error.refusal(GitHub::Error.caught)
    end

    def missing
      return github.app_problem if github.app?

      "#{@refusal}, and the workflow files there differ from the default branch's, so Cutter carried nothing: give " \
        "the release workflow a GitHub App."
    end
  end
end
