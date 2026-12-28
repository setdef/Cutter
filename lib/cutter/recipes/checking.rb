# frozen_string_literal: true

require "English"
require_relative "../anonymous"
require_relative "../unknown_release"
require_relative "channel_job"
require_relative "checked"
require_relative "place"

module Cutter
  module Recipes
    class Checking < ChannelJob
      def status(given, usual, opening)
        # A package manager may run a recipe's code, so this job never has the
        # key.
        repository = remote.recipes_repository(given, usual)
        opening.call(remote.repositories) { check(Place.new(channel, repository, it, Anonymous)) }
        0
      rescue UnknownRelease
        # The job that publishes files the issue.
        told(Checked.new({}, [$ERROR_INFO.to_s]))
      end

      private

      def check(place)
        releases = request.releases
        told(releases.checked(supply(releases, place)))
      end

      def told(checked)
        request.step.output(checked: checked.to_s)
        0
      end
    end
  end
end
