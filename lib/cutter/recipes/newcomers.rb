# frozen_string_literal: true

require_relative "../unpublishable"

module Cutter
  module Recipes
    class Newcomers
      def initialize(shelf, release)
        @shelf = shelf
        @release = release
      end

      def to_a = first.recipes.each { unclaimed(it.path) }

      def kept_out = first.kept_out

      private

      def first = @first ||= @shelf.first(@release)

      def unclaimed(path)
        return unless @shelf.checkout.read(path)

        raise Unpublishable, "#{path} is there, and has no address of a release of #{@release.repository} that " \
                             "Cutter can read; write each address in it whole"
      end
    end
  end
end
