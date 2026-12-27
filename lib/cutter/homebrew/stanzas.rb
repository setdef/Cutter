# frozen_string_literal: true

require_relative "../recipes/source"
require_relative "stanza"
require_relative "token"

module Cutter
  module Homebrew
    class Stanzas
      # What may come between a stanza's name and its text.
      BETWEEN = %i[on_sp on_lparen].freeze
      UNPAIRED = "has no sha256 after it"

      def self.of(text)
        tokens = Token.all(text).reject { BETWEEN.include?(it.kind) }
        new(tokens.each_cons(Stanza::PLAIN.size).map { Stanza.new(it) })
      end

      def initialize(stanzas)
        @stanzas = stanzas
      end

      def sources_of(release)
        # A text may be of a hash with no address before it, or an address
        # elsewhere, and there is none where the formula works it out.
        texts.filter_map { |url, hash| url&.then { Recipes::Source.of(it, hash, UNPAIRED) } }.select { it.of?(release) }
      end

      def versions = named("version").filter_map(&:text)

      def rebuilds = named("revision").map(&:name)

      def bottled? = named("bottle").any?

      private

      def texts
        # Homebrew takes a hash for the address before it.
        named("url", "sha256").slice_before { it.called?("url") }.map { |stanzas| stanzas.map(&:text) }
      end

      def named(*names) = @stanzas.select { it.called?(*names) }
    end
  end
end
