# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class RecordedTag < TagCheck
    def initialize(github, tag, trunk, stable)
      super(github, tag)
      @trunk = trunk
      @stable = stable
      @answers = {}
    end

    def problem
      # A rerun goes on past a recorded release only to move stable to it.
      "GitHub has a release #{tag} already" if published? && finished?
    end

    def finished? = recorded? && !@stable.lags?

    def published? = @answers.fetch(:published) { @answers[:published] = github.release?(tag.to_s) }

    def unfinished
      return "trunk's changelog records it, but stable doesn't point at it, so Cutter moves stable" if recorded?

      "trunk's changelog has no ## [#{tag.version}] heading yet, so Cutter records the release"
    end

    private

    def recorded? = @trunk.released?(tag.version)
  end
end
