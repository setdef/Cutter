# frozen_string_literal: true

require_relative "yaml_node"

module Cutter
  class YamlTree
    def initialize(stream)
      @documents = stream.children.to_a
      @level = @documents.map { YamlNode.new(it, 0) }
    end

    def problem
      return "it holds no YAML document" if @documents.empty?
      return "it holds more than one YAML document" if @documents.size > 1

      until @level.empty?
        found = scan
        return found if found
      end
    end

    private

    def scan
      # One level at a time, not a recursion, so that a deep file can't run
      # out of stack.
      found = @level.lazy.filter_map(&:problem).first
      @level = @level.flat_map(&:children)
      found
    end
  end
end
