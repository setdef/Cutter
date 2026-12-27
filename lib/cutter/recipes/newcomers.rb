# frozen_string_literal: true

require_relative "../unpublishable"

module Cutter
  module Recipes
    class Newcomers
      def initialize(shelf, release)
        @shelf = shelf
        @release = release
      end

      def to_a = @shelf.first(@release).each { unclaimed(it.path) }

      private

      def unclaimed(path)
        return unless @shelf.checkout.read(path)

        raise Unpublishable, "#{path} is there, and has no address of a release of #{@release.repository} that " \
                             "Cutter can read; write each address in it whole"
      end
    end
  end
end
