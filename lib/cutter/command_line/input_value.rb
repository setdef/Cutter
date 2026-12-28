# frozen_string_literal: true

require_relative "input_lists"
require_relative "input_scalars"

module Cutter
  module CommandLine
    module InputValue
      # What GitHub works out in a run, which cutter init can't read before
      # one.
      EXPRESSION = "${{"

      def self.of(key, value)
        return Expression.new if value.is_a?(String) && value.include?(EXPRESSION)

        { "release-without-tag" => Flag, "days" => Number, "branches" => Patterns, "packages" => PackageLines }
          .fetch(key, Text).new(value)
      end
    end
  end
end
