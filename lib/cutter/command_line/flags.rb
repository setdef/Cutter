# frozen_string_literal: true

require "English"
require "optparse"
require_relative "option_table"
require_relative "options"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Flags
      # The options a command line may give more than once, each time with a
      # value of its own.
      REPEATED = %i[package].freeze

      # The options that stand for another with a value, each under its key:
      # the other's key, with the value.
      ALIASES = { json: { format: "json" } }.freeze

      def initialize
        @chosen = {}
        @parser = OptionTable.parser(OptionTable::OPTIONS.keys) { |key, value| choose(key, value) }
      end

      def parse(words)
        operands = @parser.permute(words)
        [operands, Options.new(@chosen).checked]
      rescue OptionParser::ParseError
        raise UsageError.of($ERROR_INFO, OptionTable.names)
      end

      private

      def choose(key, value)
        given = ALIASES.fetch(key) { { key => value } }
        @chosen.merge!(given) { |name, old, new| REPEATED.include?(name) ? [*old, new] : new }
      end
    end
  end
end
