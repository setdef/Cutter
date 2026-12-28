# frozen_string_literal: true

require_relative "../settings_file"
require_relative "../settings_text"
require_relative "refusal"
require_relative "yaml_lines"

module Cutter
  module CommandLine
    class WrittenSettings
      def initialize(values, first)
        @values = values
        @first = first
      end

      def text = [*@first, *body].map { "#{it}\n" }.join

      def usable
        # The workflows' own check, so that init never writes a file that they
        # would stop on.
        written = text
        problem = SettingsText.new(written).problem
        problem ? raise(Refusal, "can't write #{SettingsFile::PATH}: #{problem}") : written
      end

      private

      def body
        # A file with no setting is an empty mapping, since Cutter refuses a
        # file whose document is no mapping, as an empty file's is.
        @values.empty? ? ["{}"] : YamlLines.mapping(@values, "")
      end
    end
  end
end
