# frozen_string_literal: true

module Cutter
  class YamlKeys
    def initialize(keys)
      @keys = keys
    end

    def problem
      # Psych keeps the last of two equal keys and drops the first without a
      # word, though YAML allows a key once in a mapping.
      again = @keys.select(&:key).group_by(&:key).values.find { it.size > 1 }&.last
      "it gives the key #{again.place} twice" if again
    end
  end
end
