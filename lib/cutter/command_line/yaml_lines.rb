# frozen_string_literal: true

require "json"

module Cutter
  module CommandLine
    module YamlLines
      # Characters JSON leaves as they are, which YAML can't hold as they are
      # in a quoted string, or which a reader of YAML 1.1, libyaml among them,
      # takes for a line break.
      RAW = /[\u007f-\u009f\u2028\u2029\ufeff\ufffe\uffff]/

      # A workflow's name or file that YAML reads as the string it is without
      # quotes.
      PLAIN = /\A[A-Z][A-Za-z]*(?: [A-Za-z]+)*\z|\A[\w-]+\.ya?ml\z/

      def self.mapping(values, indent) = values.flat_map { |key, value| entry("#{indent}#{key}:", value, indent) }

      def self.entry(head, value, indent)
        case value
        when Hash then value.empty? ? ["#{head} {}"] : [head, *mapping(value, "#{indent}  ")]
        when Array then list(head, value, indent)
        else ["#{head} #{scalar(value)}"]
        end
      end

      def self.list(head, items, indent)
        return ["#{head} [#{items.map { scalar(it) }.join(', ')}]"] unless items.first.is_a?(Hash)

        [head, *items.flat_map { item(it, "#{indent}  ") }]
      end

      def self.item(values, indent)
        first, *rest = mapping(values, "#{indent}  ")
        ["#{indent}- #{first.to_s.lstrip}", *rest]
      end

      def self.scalar(value) = value.is_a?(String) ? quoted(value) : value.to_s

      def self.word(text) = PLAIN.match?(text) ? text : quoted(text)

      def self.quoted(text)
        # YAML 1.1 and 1.2 both read a JSON string as the same string.
        # Quoting every string keeps a value such as `yes` or `1:30` the
        # string it is in every reader, Psych and an editor alike. Psych.dump
        # would write `0o17` and `1e3` plain, which Psych reads back as
        # strings and an editor's YAML 1.2 reads as numbers.
        JSON.generate(text).gsub(RAW) { format("\\u%04x", it.ord) }
      end
    end
  end
end
