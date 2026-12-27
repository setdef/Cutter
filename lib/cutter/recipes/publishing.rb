# frozen_string_literal: true

require "English"
require_relative "../git"
require_relative "../github/error"
require_relative "../unpublishable"
require_relative "published_tag"
require_relative "releases"

module Cutter
  module Recipes
    class Publishing
      PRERELEASE = "is a pre-release, which nobody gets who asks for no version, so Cutter leaves it out of"

      def initialize(tag, job, step)
        @tag = tag
        @job = job
        @step = step
      end

      def key = "#{@job} #{@tag}"

      def to_s = @tag.to_s

      def problems(releases, place, moot)
        return prerelease(place) if @tag.version.prerelease?

        found = place.take(releases.find(@tag), @step)
        moot.concat(older(releases, place)) if found.empty?
        found
      rescue GitHub::Error, GitFailure, Unpublishable
        [$ERROR_INFO.to_s]
      end

      private

      def older(releases, place)
        place.past(releases.older(@tag)).map { "#{@job} #{it.tag}" }
      rescue GitHub::Error, GitFailure, Unpublishable
        # The next release closes them.
        []
      end

      def prerelease(place)
        @step.notice("#{@tag} #{PRERELEASE} #{place}")
        []
      end
    end
  end
end
