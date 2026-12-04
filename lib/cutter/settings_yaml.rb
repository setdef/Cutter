# frozen_string_literal: true

require "English"
require "psych"
require_relative "yaml_tree"

module Cutter
  class SettingsYaml
    # A settings file is a few lines long. The limit bounds what Cutter
    # parses of a file from the caller's repository, before it parses any.
    LIMIT = 64 * 1024

    def initialize(text)
      @text = text
      @document = nil
    end

    # @dynamic document
    attr_reader :document

    def problem
      return "it is over 64 KiB, the most Cutter reads" if @text.bytesize > LIMIT

      YamlTree.new(Psych.parse_stream(@text)).problem || loaded
    rescue Psych::SyntaxError
      # Psych's message gives libyaml's words for what it found, and where,
      # never the file's text, after the name of a file it wasn't given.
      "it is not YAML: #{$ERROR_INFO.to_s.delete_prefix('(<unknown>): ')}"
    end

    private

    def loaded
      @document = Psych.safe_load(@text, permitted_classes: [], aliases: false)
      nil
    rescue Psych::DisallowedClass
      "it has a value YAML reads as a date, a time, or a symbol, which no setting takes; put it in quotes"
    end
  end
end
