# frozen_string_literal: true

require_relative "channel_job"
require_relative "place"

module Cutter
  module Recipes
    class Job < ChannelJob
      def status(given, usual, opening)
        told = request.told(remote)
        told.read do
          releases = request.releases
          opening.call(remote.repositories) do |shelves|
            releases.run(supply(releases, place(shelves, given, usual)), told)
          end
        end
      end

      private

      def place(shelves, given, usual)
        repository = remote.recipes_repository(given, usual)
        Place.new(channel, repository, shelves, remote.key(channel.job, request.step).of(repository))
      end
    end
  end
end
