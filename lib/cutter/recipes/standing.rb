# frozen_string_literal: true

module Cutter
  module Recipes
    class Standing
      def initialize(versions, line = "")
        @versions = versions
        @line = line.split(".")
      end

      def to_s = version.to_s

      def version = @versions.max

      def any? = @versions.any?

      def behind?(version)
        # Every address goes to the release, also when a person moved some.
        takes?(version) && @versions.any? { it < version } && @versions.none? { it > version }
      end

      private

      def takes?(version) = version.to_s.split(".").first(@line.size) == @line
    end
  end
end
