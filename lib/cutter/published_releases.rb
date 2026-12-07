# frozen_string_literal: true

require "json"
require_relative "published_release"

module Cutter
  class PublishedReleases
    def initialize(env, packages, judge, carriers)
      @released = JSON.parse(env.fetch("CUTTER_RELEASES")).values
      @packages = packages
      @judge = judge
      @carriers = carriers
    end

    def outcomes
      # A run for trunk may release several packages, each onto its own lines.
      @released.flat_map do |release|
        PublishedRelease.new(release.fetch("tag"), release.fetch("commit"), @packages, @judge, @carriers).outcomes
      end
    end
  end
end
