# frozen_string_literal: true

module Cutter
  module Recipes
    class Installed
      def initialize(shelf, release)
        @shelf = shelf
        @release = release
        @found = shelf.recipes.select { it.standing(release).any? }
      end

      # @dynamic found
      attr_reader :found

      def behind
        @shelf.following(found, @release).select { it.standing(@release).behind?(@release.version) }
      end

      def past? = !found.empty? && behind.empty?
    end
  end
end
