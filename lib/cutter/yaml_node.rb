# frozen_string_literal: true

require "psych"
require_relative "yaml_keys"

module Cutter
  class YamlNode
    # Deeper than any setting nests, and far shallower than the nesting at
    # which Psych's loader runs out of stack.
    DEPTH = 16

    def initialize(node, depth)
      @node = node
      @depth = depth
      @key = (node.value if node.is_a?(Psych::Nodes::Scalar))
    end

    # @dynamic key
    attr_reader :key

    def problem = own || twice

    def children = @node.children.to_a.map { YamlNode.new(it, @depth + 1) }

    def place = "at line #{@node.start_line + 1}, column #{@node.start_column + 1}"

    private

    def own
      return "it has an alias #{place}, and Cutter reads none" if @node.is_a?(Psych::Nodes::Alias)
      # Psych's safe loading reads a tag outside YAML's core schema as if it
      # were absent, and raises, quoting the value, on a core tag that the
      # node doesn't fit, as `!!float` on a word or `!!str` on a mapping.
      return "it has a tag #{place}, and Cutter reads none" if @node.tag

      "it nests mappings and lists more than #{DEPTH} deep #{place}" if @depth > DEPTH
    end

    def twice
      return unless @node.is_a?(Psych::Nodes::Mapping)

      YamlKeys.new(children.each_slice(2).map(&:first)).problem
    end
  end
end
