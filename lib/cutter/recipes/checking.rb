# frozen_string_literal: true

require "English"
require_relative "../anonymous"
require_relative "../unknown_release"
require_relative "checked"
require_relative "place"
require_relative "remote"
require_relative "request"
require_relative "supply"

module Cutter
  module Recipes
    class Checking
      def initialize(channel, env, input, streams)
        out, log = streams
        @channel = channel
        @remote = Remote.new(env, input, log)
        @request = Request.new(env, channel, out)
      end

      def status(given, usual, opening)
        # A package manager may run a recipe's code, so this job never has the
        # key.
        repository = @remote.recipes_repository(given, usual)
        opening.call(@remote.repositories) { check(Place.new(@channel, repository, it, Anonymous)) }
        0
      rescue UnknownRelease
        # The job that publishes files the issue.
        told(Checked.new({}, [$ERROR_INFO.to_s]))
      end

      private

      def check(place)
        releases = @request.releases
        published = @remote.releases
        @request.preview(releases, place, published)
        told(releases.checked(Supply.new(published, place)))
      end

      def told(checked)
        @request.step.output(checked: checked.to_s)
        0
      end
    end
  end
end
