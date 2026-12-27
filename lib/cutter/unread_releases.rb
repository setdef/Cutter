# frozen_string_literal: true

require_relative "issues/concern"

module Cutter
  class UnreadReleases
    def initialize(job, channel, reference)
      @job = job
      @channel = channel
      @reference = reference
    end

    def key = "#{@job} releases"

    def concern(problem)
      Issues::Concern.new(
        key:, title: "Cutter can't tell which releases to publish to #{@channel}", happened: [problem],
        tried: "Cutter tried to read the `releases` input of [the #{@channel} workflow](#{@reference}).",
        todo: "Give the input `${{ needs.release.outputs.releases }}`, from the job that calls Cutter's release " \
              "workflow. The next release closes this issue."
      )
    end
  end
end
