# frozen_string_literal: true

require "English"
require "optparse"
require_relative "options"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Flags
      # Each option's words for OptionParser, under the key its value goes
      # under.
      OPTIONS = {
        directory: ["-C", "--directory DIR", "Run as if cutter started in DIR"],
        config: ["--config FILE", "Read the settings from FILE, or standard input for -"],
        format: ["--format FORMAT", "Write the answer as text, json, or github"],
        json: ["--json", "Write the answer as json, as --format json does"],
        quiet: ["-q", "--quiet", "Leave out the line that sums up the answer"],
        color: ["--no-color", "Write no color, as when NO_COLOR is set"],
        help: ["-h", "--help", "Show this help, or the help of the command"],
        version: ["--version", "Show cutter's version"],
        debug: ["--debug", "Show each git command, and an unexpected error's trace"]
      }.freeze

      # The key of each option every command takes.
      GLOBAL = %i[directory config format json quiet color help version debug].freeze

      # The options that stand for another with a value, each under its key:
      # the other's key, with the value.
      ALIASES = { json: { format: "json" } }.freeze

      def self.parser(keys)
        bare.tap do |parser|
          OPTIONS.slice(*keys).each { |key, words| parser.on(*words) { yield key, it } }
        end
      end

      def self.summary(keys) = parser(keys) { nil }.to_a.join

      def self.bare
        # With no banner, the parser's lines are its options alone, in columns
        # that fit 80 characters.
        parser = OptionParser.new("", 22, "  ")
        # OptionParser's own --help, --version, and completion options print
        # and end the process.
        parser.base.long.clear
        # An abbreviation that works today would mean another option once a
        # longer one starts the same way.
        parser.require_exact = true
        parser
      end

      def initialize
        @chosen = {}
        @parser = Flags.parser(OPTIONS.keys) { |key, value| choose(key, value) }
      end

      def parse(words)
        operands = @parser.permute(words)
        [operands, Options.new(@chosen).checked]
      rescue OptionParser::ParseError
        raise UsageError.of($ERROR_INFO, names)
      end

      private

      def choose(key, value) = @chosen.merge!(ALIASES.fetch(key) { { key => value } })

      def names = OPTIONS.values.flat_map { |words| words.grep(/\A-/) }.map { it.split.first.to_s }
    end
  end
end
