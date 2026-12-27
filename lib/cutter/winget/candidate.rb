# frozen_string_literal: true

require_relative "first_manifests"

module Cutter
  module WinGet
    class Candidate
      # @dynamic version
      attr_reader :version

      def initialize(version, assets, about)
        @version = version
        @assets = assets
        @about = about
      end

      def manifests(identifier, past)
        # GitHub answers for the repository only when a package has no words
        # yet.
        past&.raised(@version.to_s, @assets) ||
          FirstManifests.new(identifier, @version.to_s, @about.call).to_h(@assets)
      end
    end
  end
end
