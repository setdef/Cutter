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

      def problems(supply, moot)
        return prerelease(supply) if @tag.version.prerelease?

        found = supply.put(@tag, @step)
        moot.concat(older(supply)) if found.empty?
        found
      rescue GitHub::Error, GitFailure, Unpublishable
        [$ERROR_INFO.to_s]
      end

      def verdicts(supply, stopped)
        # A pre-release goes in no recipe, so there is none to check.
        @tag.version.prerelease? ? {} : supply.verdicts(@tag)
      rescue GitHub::Error, GitFailure, Unpublishable
        stopped << $ERROR_INFO.to_s
        {}
      end

      private

      def older(supply)
        supply.past(@tag).map { "#{@job} #{it.tag}" }
      rescue GitHub::Error, GitFailure, Unpublishable
        # The next release closes them.
        []
      end

      def prerelease(supply)
        @step.notice("#{@tag} #{PRERELEASE} #{supply}")
        []
      end
    end
  end
end
