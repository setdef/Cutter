# frozen_string_literal: true

module Cutter
  module Homebrew
    class Stanza
      # The tokens of a stanza whose text is a string that Ruby takes as it is
      # written. One that the formula works out has other tokens in it.
      PLAIN = %i[on_ident on_tstring_beg on_tstring_content on_tstring_end].freeze

      def initialize(tokens)
        @tokens = tokens
      end

      def name = @tokens.fetch(0)

      def called?(*names) = name.kind == PLAIN.first && names.include?(name.text)

      def text = (@tokens.fetch(2) if @tokens.map(&:kind) == PLAIN)
    end
  end
end
