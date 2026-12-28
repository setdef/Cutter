# frozen_string_literal: true

module Cutter
  module Recipes
    class Supply
      def initialize(releases, place)
        # A project's published releases, and where their recipes are.
        @releases = releases
        @place = place
      end

      def to_s = @place.to_s

      def put(tag, step) = @place.take(@releases.find(tag), step)

      def verdicts(tag) = @place.verdicts(@releases.find(tag))

      def past(tag) = @place.past(@releases.older(tag))
    end
  end
end
