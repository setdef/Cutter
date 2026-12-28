# frozen_string_literal: true

require_relative "place"
require_relative "remote"
require_relative "request"
require_relative "supply"

module Cutter
  module Recipes
    class Job
      def initialize(channel, env, input, streams)
        out, log = streams
        @channel = channel
        @remote = Remote.new(env, input, log)
        @request = Request.new(env, channel, out)
      end

      def status(given, usual, opening)
        told = @request.told(@remote)
        told.read do
          releases = @request.releases
          opening.call(@remote.repositories) do |shelves|
            publish(releases, place(shelves, given, usual), told)
          end
        end
      end

      private

      def place(shelves, given, usual)
        repository = @remote.recipes_repository(given, usual)
        Place.new(@channel, repository, shelves, @remote.key(@channel.job, @request.step).of(repository))
      end

      def publish(releases, place, told)
        published = @remote.releases
        @request.preview(releases, place, published)
        releases.run(Supply.new(published, place), told)
      end
    end
  end
end
