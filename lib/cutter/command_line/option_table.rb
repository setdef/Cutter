# frozen_string_literal: true

require "optparse"

module Cutter
  module CommandLine
    module OptionTable
      # Each option's words for OptionParser, under the key its value goes
      # under.
      OPTIONS = {
        directory: ["-C", "--directory DIR", "Run as if cutter started in DIR"],
        config: ["--config FILE", "Use FILE as the settings file; lint reads - as standard input"],
        # No list of values here: OptionParser completes a prefix of one, as
        # `js` to `json`, even with require_exact.
        format: ["--format FORMAT"],
        json: ["--json", "Write the answer as json, as --format json does"],
        quiet: ["-q", "--quiet", "Leave out the line that sums up the answer"],
        color: ["--no-color", "Write no color, as when NO_COLOR is set"],
        help: ["-h", "--help", "Show this help, or the help of the command"],
        version: ["--version", "Show cutter's version"],
        debug: ["--debug", "Show each git command, and an unexpected error's trace"],
        force: ["--force", "Write over a settings file that exists"],
        dry_run: ["-n", "--dry-run", "Show the file it would write, and write nothing"],
        changelog: ["--changelog PATH", "Release one project, with the changelog at PATH"],
        package: ["--package PREFIX=CHANGELOG", "Release a package apart; give one for each"],
        no_input: ["--no-input", "Ask nothing, and fail when an answer is needed"],
        places: ["--places", "List every place Cutter keeps your version in"]
      }.freeze

      ANY_FORMAT = "Write the answer in a format; a command's help lists its own"

      # The key of each option every command takes.
      GLOBAL = %i[directory config format json quiet color help version debug].freeze

      # The key of each option that chooses the format of a document, which
      # a command that writes none doesn't take.
      DOCUMENT = %i[format json].freeze

      def self.parser(keys, formats = nil)
        bare.tap do |parser|
          described(formats).slice(*keys).each { |key, words| parser.on(*words) { yield key, it } }
        end
      end

      def self.described(formats)
        # The commands write different formats, so the help of a command
        # names its own, and the help of cutter names none.
        format = [*OPTIONS.fetch(:format), formats ? "Write the answer as #{list(formats)}" : ANY_FORMAT]
        OPTIONS.merge(format:)
      end

      def self.list(names)
        *rest, last = names
        rest.size > 1 ? "#{rest.join(', ')}, or #{last}" : names.join(" or ")
      end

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

      def self.summary(keys, formats = nil) = parser(keys, formats) { nil }.to_a.join

      def self.word(key) = OPTIONS.fetch(key).grep(/\A--/).fetch(0).split.fetch(0)

      def self.names = OPTIONS.values.flat_map { |words| words.grep(/\A-/) }.map { it.split.first.to_s }
    end
  end
end
