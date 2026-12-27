# frozen_string_literal: true

require "English"
require "psych"

module Cutter
  class SettingsYaml
    # A repository of many packages declares hundreds of version files. The
    # limit bounds what Cutter parses of a file from the caller's repository,
    # before it parses any, and stays under the 1 MB up to which GitHub's
    # contents API supports all of its features.
    LIMIT = 512 * 1024

    module NoAliases
      def self.allowed? = false

      def self.problem(_text)
        # Psych says what it finds, so there is nothing to look for first.
        nil
      end
    end

    def initialize(text, aliases = NoAliases)
      @text = text
      @aliases = aliases
      @document = nil
      @syntax = nil
    end

    def problem = oversized || read

    # @dynamic document
    attr_reader :document

    def line = @syntax&.line

    def column = @syntax&.column

    private

    def oversized = ("it is over 512 KiB, the most Cutter reads" if @text.bytesize > LIMIT)

    def read
      @aliases.problem(@text) || load
    rescue Psych::SyntaxError
      # Psych's message gives libyaml's words for what it found, and where,
      # never the file's text, after the name of a file it wasn't given.
      @syntax = $ERROR_INFO
      "it is not YAML: #{@syntax.to_s.delete_prefix('(<unknown>): ')}"
    rescue StandardError, SystemStackError
      # What safe_load refuses by default, such as an alias or a class it
      # doesn't permit. It also raises an ArgumentError, or another error,
      # for a tag whose value doesn't fit, as `!!float x` does, and a
      # SystemStackError for nesting too deep for it, so that a file from
      # the caller's repository can't end the run with a backtrace.
      "Psych, Ruby's YAML reader, refuses it: #{$ERROR_INFO}"
    end

    def load
      @document = Psych.safe_load(@text, aliases: @aliases.allowed?)
      nil
    end
  end
end
