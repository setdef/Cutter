# frozen_string_literal: true

require "psych"

module Cutter
  module CommandLine
    module YamlNodes
      def self.find(node, steps)
        return if steps.empty?

        key, value = child(node, steps.fetch(0))
        steps.size == 1 ? key || value : find(value, steps.drop(1))
      end

      def self.child(node, step)
        case node
        when Psych::Nodes::Mapping then pair(node, step)
        when Psych::Nodes::Sequence then [nil, node.children[step]] if step.is_a?(Integer)
        end
      end

      def self.pair(mapping, name)
        pairs = mapping.children.each_slice(2).to_a
        pairs.rfind { |key, _| key.is_a?(Psych::Nodes::Scalar) && key.value == name }
      end
    end
  end
end
