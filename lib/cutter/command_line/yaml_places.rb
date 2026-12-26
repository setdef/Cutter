# frozen_string_literal: true

require "psych"
require_relative "place"
require_relative "yaml_nodes"

module Cutter
  module CommandLine
    class YamlPlaces
      def initialize(text)
        @text = text
      end

      def at(steps)
        # No steps stand for the whole file, which Cutter may have refused to
        # parse.
        Place.of_node((YamlNodes.find(document, steps) unless steps.empty?))
      end

      private

      def document = Psych.parse_stream(@text).children.first&.root
    end
  end
end
