# frozen_string_literal: true

require_relative "yaml_node"

module Cutter
  class YamlTree
    def initialize(stream)
      @documents = stream.children.to_a.map { YamlNode.new(it, 0) }
      @level = @documents
      @document = nil
    end

    # @dynamic document
    attr_reader :document

    def problem
      return "it holds no YAML document" if @documents.empty?
      return "it holds more than one YAML document" if @documents.size > 1

      walk.tap { @document = @documents.flat_map(&:children).fetch(0).value unless it }
    end

    private

    def walk
      until @level.empty?
        found = scan
        return found if found
      end
    end

    def scan
      # One level at a time, not a recursion, so that a deep file can't run
      # out of stack. A collection's value is filled as soon as its children
      # are made, and theirs a level later.
      found = @level.lazy.filter_map(&:problem).first
      @level.each(&:fill)
      @level = @level.flat_map(&:children)
      found
    end
  end
end
