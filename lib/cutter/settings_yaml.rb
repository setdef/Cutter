# frozen_string_literal: true

require "English"
require "psych"
require_relative "yaml_depth"

module Cutter
  class SettingsYaml
    # A repository of many packages declares hundreds of version files. The
    # limit bounds what Cutter parses of a file from the caller's repository,
    # before it parses any, and stays under the 1 MB up to which GitHub's
    # contents API supports all of its features.
    LIMIT = 512 * 1024

    # libyaml's time to read brackets grows with the square of how deep they
    # nest, so the size limit alone lets a file of brackets run for minutes.
    # A file Cutter can use nests five deep.
    DEEPEST = 32

    def initialize(text)
      @text = text
      @document = nil
      @syntax = nil
    end

    def problem = oversized || too_deep || read

    # @dynamic document
    attr_reader :document

    def line = @syntax&.line

    def column = @syntax&.column

    private

    def oversized = ("it is over 512 KiB, the most Cutter reads" if @text.bytesize > LIMIT)

    def too_deep
      "it nests lists and mappings more than #{DEEPEST} deep, the most Cutter reads" if YamlDepth.over?(@text, DEEPEST)
    end

    def read
      @document = Psych.safe_load(@text)
      nil
    rescue Psych::SyntaxError
      # Psych's message gives libyaml's words for what it found, and where,
      # never the file's text, after the name of a file it wasn't given.
      @syntax = $ERROR_INFO
      "it is not YAML: #{@syntax.to_s.delete_prefix('(<unknown>): ')}"
    rescue StandardError
      # What safe_load refuses by default, such as an alias or a class it
      # doesn't permit. It also raises an ArgumentError, or another error,
      # for a tag whose value doesn't fit, as `!!float x` does, so that a
      # file from the caller's repository can't end the run with a backtrace.
      "Psych, Ruby's YAML reader, refuses it: #{$ERROR_INFO}"
    end
  end
end
