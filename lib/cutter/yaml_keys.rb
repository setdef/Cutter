# frozen_string_literal: true

module Cutter
  class YamlKeys
    def initialize(keys)
      @keys = keys
    end

    def problem = merge || twice

    private

    def merge
      # Psych merges a mapping under a key `<<`, quoted or not, as YAML 1.1
      # did, and its keys replace those given before it.
      found = @keys.find { it.key == "<<" }
      "it has a merge key << #{found.place}, and Cutter reads none" if found
    end

    def twice
      # Psych keeps the last of two equal keys and drops the first without a
      # word, though YAML allows a key once in a mapping.
      again = @keys.select(&:key).group_by(&:key).values.find { it.size > 1 }&.last
      "it gives the key #{again.place} twice" if again
    end
  end
end
