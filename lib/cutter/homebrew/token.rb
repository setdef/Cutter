# frozen_string_literal: true

require "ripper"
require_relative "../recipes/edit"

module Cutter
  module Homebrew
    class Token
      def self.all(text)
        place = 0
        Ripper.lex(text).map do |_, kind, words|
          new(kind, words, place).tap { place += words.bytesize }
        end
      end

      # @dynamic kind, text, place
      attr_reader :kind, :text, :place

      def initialize(kind, text, place)
        @kind = kind
        @text = text
        @place = place
      end

      def edit(other) = Recipes::Edit.new(place, text.bytesize, other)
    end
  end
end
