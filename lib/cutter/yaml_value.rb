# frozen_string_literal: true

require "psych"
require_relative "core_schema"

module Cutter
  module YamlValue
    def self.of(node)
      case node
      when Psych::Nodes::Scalar then scalar(node)
      when Psych::Nodes::Sequence then []
      when Psych::Nodes::Mapping then {}
      end
    end

    def self.scalar(node)
      # Quoted and block scalars are strings, whatever their text.
      text = node.value
      node.style == Psych::Nodes::Scalar::PLAIN ? CoreSchema.plain(text) : text
    end

    def self.fill(value, values)
      value.concat(values) if value.is_a?(Array)
      value.merge!(values.each_slice(2).to_h) if value.is_a?(Hash)
    end
  end
end
