# frozen_string_literal: true

require_relative "first_manifests"

module Cutter
  module WinGet
    class Candidate
      # @dynamic version
      attr_reader :version

      def initialize(version, assets, contents, about)
        @version = version
        @assets = assets
        @contents = contents
        @about = about
      end

      def after(past) = past.raised(@version.to_s, @assets)

      def first(identifier) = FirstManifests.new(identifier, @version.to_s, @about.call).to_h(@assets, @contents)
    end
  end
end
