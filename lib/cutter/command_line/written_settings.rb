# frozen_string_literal: true

require_relative "yaml_lines"

module Cutter
  module CommandLine
    class WrittenSettings
      def initialize(values, first)
        @values = values
        @first = first
      end

      def text = [*@first, *body].map { "#{it}\n" }.join

      private

      def body
        # A file with no setting is an empty mapping, since Cutter refuses a
        # file whose document is no mapping, as an empty file's is.
        @values.empty? ? ["{}"] : YamlLines.mapping(@values, "")
      end
    end
  end
end
