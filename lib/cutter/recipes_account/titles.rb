# frozen_string_literal: true

module Cutter
  module RecipesAccount
    Titles = Data.define(:project, :channel, :rival)

    class Titles
      # @dynamic project, channel, rival

      def own = of(channel)

      def rivals = of(rival)

      def earlier = "Cutter, for the releases of #{project}"

      private

      def of(name) = "Cutter, for the #{name} releases of #{project}"
    end
  end
end
