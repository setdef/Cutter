# frozen_string_literal: true

require "psych"
require_relative "yaml_keys"
require_relative "yaml_value"

module Cutter
  class YamlNode
    # Deeper than any setting nests.
    DEPTH = 16

    def initialize(node, depth)
      @node = node
      @depth = depth
      @value = YamlValue.of(node)
      @children = nil
    end

    # @dynamic value
    attr_reader :value

    def problem = own || keys

    def children = @children ||= @node.children.to_a.map { YamlNode.new(it, @depth + 1) }

    def fill = YamlValue.fill(@value, children.map(&:value))

    def place = "at line #{@node.start_line + 1}, column #{@node.start_column + 1}"

    def scalar? = @node.is_a?(Psych::Nodes::Scalar)

    def collection? = @node.is_a?(Psych::Nodes::Sequence) || @node.is_a?(Psych::Nodes::Mapping)

    private

    def own
      return "it has an alias #{place}, and Cutter reads none" if @node.is_a?(Psych::Nodes::Alias)
      # No setting needs a tag that quotes don't give.
      return "it has a tag #{place}, and Cutter reads none" if @node.tag

      "it nests mappings and lists more than #{DEPTH} deep #{place}" if @depth > DEPTH
    end

    def keys
      return unless @node.is_a?(Psych::Nodes::Mapping)

      YamlKeys.new(children.each_slice(2).map(&:first)).problem
    end
  end
end
