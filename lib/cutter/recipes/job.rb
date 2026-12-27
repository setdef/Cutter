# frozen_string_literal: true

require_relative "remote"
require_relative "request"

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
        @remote.place(@channel, @remote.recipes_repository(given, usual), shelves)
      end

      def publish(releases, place, told)
        published = @remote.releases
        @request.preview(releases, place, published)
        releases.run(published, place, told)
      end
    end
  end
end
