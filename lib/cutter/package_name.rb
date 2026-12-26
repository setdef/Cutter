# frozen_string_literal: true

module Cutter
  class PackageName
    # What stands for the name in an entry that every package shares.
    TEXT = "{package}"
    # The keys of an entry that TEXT may stand in.
    KEYS = %w[path paths before after below].freeze

    def self.shared?(declaration) = declaration.values_at(*KEYS).compact.any? { it.include?(TEXT) }

    def initialize(name)
      @name = name
    end

    def in(text) = text.gsub(TEXT) { @name }

    def fill(declaration) = declaration.merge(declaration.slice(*KEYS).transform_values { self.in(it) })
  end
end
