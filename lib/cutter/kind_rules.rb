# frozen_string_literal: true

require_relative "backport_rules"

module Cutter
  class KindRules
    def initialize(kind, rules)
      @kind = kind
      @rules = rules.map { BackportRules.read(it) }
    end

    # @dynamic kind
    attr_reader :kind

    def names(lines, now) = @rules.flat_map { it.names(lines, now) }
  end
end
