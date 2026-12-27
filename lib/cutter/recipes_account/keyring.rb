# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Keyring
      def initialize(keys, titles, rival)
        @keys = keys
        @titles = titles
        # Kept, since each look at the repository clones it.
        @shared = Hash.new { |known, key| known[key] = rival.call }
      end

      def writable? = sure.any? { !it.fetch("read_only") }

      def outdated = titled(@titles.own) + (spared? ? [] : titled(@titles.earlier))

      def spared = spared? ? titled(@titles.earlier) : []

      def add(key) = @keys.add(@titles.own, key)

      def delete(key) = @keys.delete(key)

      private

      def sure
        # A key with the earlier title may be either channel's. Where the other
        # may push there too, only a new key is sure to be this one's.
        titled(@titles.own) + (shared? ? [] : titled(@titles.earlier))
      end

      def spared?
        # The other channel has another key once it has one of its own.
        shared? && titled(@titles.rivals).empty?
      end

      def shared? = @shared[:rival]

      def titled(title) = @keys.all.select { it["title"] == title }
    end
  end
end
