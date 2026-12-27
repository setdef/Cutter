# frozen_string_literal: true

module Cutter
  class KindRules
    def initialize(kind, rules)
      @kind = kind
      @rules = rules
    end

    # @dynamic kind
    attr_reader :kind

    def names(lines, now) = @rules.flat_map { it.names(lines, now) }
  end
end
