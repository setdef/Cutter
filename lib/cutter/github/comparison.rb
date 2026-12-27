# frozen_string_literal: true

require_relative "history_between"

module Cutter
  module GitHub
    class Comparison
      def initialize(json)
        @json = json
      end

      def ahead?
        # GitHub compares `base...head` as `git log base..head` would, and
        # says `ahead` when `head` has commits `base` lacks and lacks none of
        # its.
        status == "ahead"
      end

      def before? = ahead? || (status == "diverged" && stands?)

      def held?
        # A branch whose tip is a version commit's parent is `behind` it.
        %w[ahead identical].include?(status) || stands?
      end

      private

      def stands?
        HistoryBetween.commit(@json.fetch("base_commit")).version_base == @json.fetch("merge_base_commit").fetch("sha")
      end

      def status = @json.fetch("status")
    end
  end
end
