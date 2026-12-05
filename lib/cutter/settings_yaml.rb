# frozen_string_literal: true

require "English"
require "psych"

module Cutter
  class SettingsYaml
    # A settings file is a few lines long. The limit bounds what Cutter
    # parses of a file from the caller's repository, before it parses any.
    LIMIT = 64 * 1024

    def initialize(text)
      @text = text
      @document = nil
      @syntax = nil
    end

    def problem = oversized || read

    # @dynamic document
    attr_reader :document

    def line = @syntax&.line

    def column = @syntax&.column

    private

    def oversized = ("it is over 64 KiB, the most Cutter reads" if @text.bytesize > LIMIT)

    def read
      @document = Psych.safe_load(@text)
      nil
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
  end
end
