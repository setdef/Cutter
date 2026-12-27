# frozen_string_literal: true

require_relative "place"
require_relative "requests"

module Cutter
  module WinGet
    class Standing
      def initialize(main, package, requests)
        @main = main
        @package = package
        @newest = [*package.versions, requests.find(main)&.version].compact.max || Requests::NONE
      end

      def published?(version) = @package.versions.include?(version)

      def superseded?(version) = place(version).superseded?

      def branch(version)
        # A patch of an older line never takes the place of a newer version,
        # and the next release never takes the patch's.
        place(version).behind? ? "#{@main}-#{version}" : @main
      end

      private

      def place(version) = Place.new(version, @newest)
    end
  end
end
