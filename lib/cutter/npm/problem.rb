# frozen_string_literal: true

module Cutter
  module Npm
    class Problem
      AGAIN = "Put right what the lines under What happened say, then run the `npm` job of the run named below again."

      def self.all(texts) = texts.map { new(it) }

      def initialize(text)
        @text = text
      end

      def to_s = @text

      def remedy = AGAIN
    end
  end
end
