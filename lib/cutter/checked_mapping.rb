# frozen_string_literal: true

module Cutter
  class CheckedMapping
    def initialize(values, path, rule)
      @values = values
      @path = path
      @rule = rule
    end

    def problem = strange || missing || each

    private

    def strange
      keys = @values.keys
      return @path.problem("has a key that is not a string") unless keys.all?(String)

      keys.find { !@rule.known?(it) }&.then { @rule.stranger(@path.key(it)) }
    end

    def missing = @rule.absent(@values)&.then { @path.problem("has no #{it}") }

    def each = @values.lazy.filter_map { |key, value| @rule.check(key, value, @path.key(key)) }.first
  end
end
