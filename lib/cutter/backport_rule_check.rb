# frozen_string_literal: true

require_relative "mapping_rule"

module Cutter
  module BackportRuleCheck
    def self.count(value, path)
      whole = value.is_a?(Integer) || (value.is_a?(Float) && value.finite? && value == value.floor)
      path.problem("is not a whole number above 0") unless whole && value.positive?
    end

    KEYS = MappingRule.new({ "newest-minors" => method(:count), "newest-majors" => method(:count),
                             "released-within-days" => method(:count) },
                           stranger: "is not a rule of the backport policy's")

    def self.call(value, path) = KEYS.call(value, path) || several(value.size, path)

    def self.several(size, path)
      return if size == 1

      path.problem(size.zero? ? "has no rule" : "gives #{size} rules: give each in a mapping of its own")
    end
  end
end
