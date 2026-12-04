# frozen_string_literal: true

module Cutter
  class YamlKeys
    def initialize(keys)
      @keys = keys
    end

    def problem = collection || merge || twice

    private

    def collection
      # No setting's key is a list or a mapping, and a key whose value its
      # children fill later can't be compared with the others yet.
      found = @keys.find(&:collection?)
      "it has a key #{found.place} that is a list or a mapping, and Cutter reads none" if found
    end

    def merge
      # YAML 1.2 has no merge key, but a reader of YAML 1.1, as Psych's
      # loader is, merges the mapping under a key `<<`, quoted or not, over
      # the keys given before it.
      found = @keys.find { it.value == "<<" }
      "it has a merge key << #{found.place}, and Cutter reads none" if found
    end

    def twice
      # YAML allows a key once in a mapping, and `~` and `null` are one key,
      # as `b` and `'b'` are.
      again = @keys.select(&:scalar?).group_by(&:value).values.find { it.size > 1 }&.last
      "it gives the key #{again.place} twice" if again
    end
  end
end
