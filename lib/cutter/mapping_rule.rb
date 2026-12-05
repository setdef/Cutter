# frozen_string_literal: true

require_relative "checked_mapping"

module Cutter
  class MappingRule
    def initialize(rules, stranger:, required: [])
      @rules = rules
      @stranger = stranger
      @required = required
    end

    def call(value, path)
      value.is_a?(Hash) ? CheckedMapping.new(value, path, self).problem : path.problem("is not a mapping")
    end

    def known?(key) = @rules.key?(key)

    def stranger(path) = path.problem(@stranger)

    def absent(value) = @required.find { !value.key?(it) }

    def check(key, value, path) = @rules.fetch(key).call(value, path)
  end
end
