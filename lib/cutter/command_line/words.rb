# frozen_string_literal: true

module Cutter
  module CommandLine
    class Words
      HELP = %w[-h --help].freeze

      def initialize(words)
        @words = words
      end

      def help? = optional.intersect?(HELP)

      def debug? = optional.include?("--debug")

      def no_color? = optional.include?("--no-color")

      def first_of(names) = optional.find { names.include?(it) }

      private

      def optional
        # Every word after `--` is an operand, whatever it starts with.
        @words.take_while { it != "--" }
      end
    end
  end
end
