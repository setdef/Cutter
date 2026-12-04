# frozen_string_literal: true

module Cutter
  module CoreSchema
    # The tag resolution of YAML 1.2.2's core schema, section 10.3.2, for a
    # plain scalar: each pattern must match the whole text, the first that
    # matches gives the value, and a text no pattern matches is a string.
    RULES = {
      /\A(?:null|Null|NULL|~|)\z/ => ->(_) {},
      /\A(?:true|True|TRUE)\z/ => ->(_) { true },
      /\A(?:false|False|FALSE)\z/ => ->(_) { false },
      /\A[-+]?[0-9]+\z/ => ->(text) { Integer(text, 10) },
      /\A0o[0-7]+\z/ => ->(text) { Integer(text.delete_prefix("0o"), 8) },
      /\A0x[0-9a-fA-F]+\z/ => ->(text) { Integer(text.delete_prefix("0x"), 16) },
      /\A[-+]?(?:\.[0-9]+|[0-9]+(?:\.[0-9]*)?)(?:[eE][-+]?[0-9]+)?\z/ => ->(text) { Float(text) },
      /\A[-+]?\.(?:inf|Inf|INF)\z/ => ->(text) { text.start_with?("-") ? -Float::INFINITY : Float::INFINITY },
      /\A\.(?:nan|NaN|NAN)\z/ => ->(_) { Float::NAN }
    }.freeze

    def self.plain(text)
      rule = RULES.find { |pattern, _| pattern.match?(text) }
      rule ? rule.last.call(text) : text
    end
  end
end
