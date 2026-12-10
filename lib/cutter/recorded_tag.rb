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

    def finished? = @answers.fetch(:finished) { @answers[:finished] = recorded? && !@stable.lags? }

    def published? = @answers.fetch(:published) { @answers[:published] = github.release?(tag.to_s) }

    def done = "GitHub has a release #{tag} already, and its record is finished, so this run has nothing left to do"

    def unfinished
      return "trunk's changelog records it, but stable doesn't point at it, so Cutter moves stable" if recorded?

      "trunk's changelog has no ## [#{tag.version}] heading yet, so Cutter records the release"
    end

    private

    def recorded?
      # A pre-release has no record: its entries stay under Unreleased for
      # the release of its major version.
      tag.prerelease? || @trunk.released?(tag.version)
    end
  end
end
