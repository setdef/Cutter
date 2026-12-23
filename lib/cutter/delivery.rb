# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "hold"
require_relative "release_concerns"

module Cutter
  class Delivery
    def initialize(env, github, tagging, candidate)
      @env = env
      @github = github
      @tagging = tagging
      @candidate = candidate
    end

    def to(report, err)
      return stopped(err) || published(report) unless @candidate.published?

      # A rerun of a run that published the release goes on to record it.
      report.unfinished(tagged, @candidate.publication.unfinished)
      released
    end

    private

    def stopped(err)
      @tagging.make
      unpublished { @candidate.publish(@github, err) }
    end

    def unpublished
      yield
      nil
    rescue GitHub::Error
      # The tag uses its version up, so no later commit's run makes this
      # release.
      message = "#{$ERROR_INFO}; run the release job again"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.unpublished(tagged.tag, message)])
    end

    def published(report)
      report.published(tagged)
      released
    end

    def released = Hold.released(@env.fetch("GITHUB_REF_NAME"))

    def tagged = @tagging.tagged
  end
end
