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
      @tree = nil
    end

    def problem
      return "it is over 64 KiB, the most Cutter reads" if @text.bytesize > LIMIT

      # The values are built from the tree, by the rules of YAML 1.2's core
      # schema, never by Psych's loader, which follows YAML 1.1.
      (@tree = YamlTree.new(Psych.parse_stream(@text))).problem
    rescue Psych::SyntaxError
      # Psych's message gives libyaml's words for what it found, and where,
      # never the file's text, after the name of a file it wasn't given.
      "it is not YAML: #{$ERROR_INFO.to_s.delete_prefix('(<unknown>): ')}"
    end

    def document = @tree&.document
  end
end
