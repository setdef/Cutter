# frozen_string_literal: true

require_relative "place"
require_relative "requests"

module Cutter
  module WinGet
    class Standing
      def initialize(identifier, package, requests)
        @identifier = identifier
        @package = package
        @newest = [*package.versions, requests.find(identifier.branch)&.version].compact.max || Requests::NONE
      end

      def over(version)
        return "has" if @package.versions.include?(version)

        "has or gets a newer version than" if place(version).superseded?
      end

      def branch(version) = place(version).branch(@identifier)

      private

      def place(version) = Place.new(version, @newest)
    end
  end
end
