# frozen_string_literal: true

require_relative "history_between"

module Cutter
  module GitHub
    class Comparison
      def initialize(json)
        @json = json
      end

      def place
        # GitHub compares `base...head` as `git log base..head` would, and
        # says `ahead` when `head` has commits `base` lacks and lacks none of
        # its.
        case status
        when "ahead" then :before
        when "diverged" then (:before if stands?)
        when "behind" then (:over if stands?)
        end
      end

      def reached? = %w[ahead identical].include?(status)

      def held?
        # A branch whose tip is a version commit's parent is `behind` it.
        reached? || stands?
      end

      private

      def stands?
        HistoryBetween.commit(@json.fetch("base_commit")).version_base == @json.fetch("merge_base_commit").fetch("sha")
      end

      def status = @json.fetch("status")
    end
  end
end
