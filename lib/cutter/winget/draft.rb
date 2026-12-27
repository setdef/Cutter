# frozen_string_literal: true

require_relative "../issues/literal"

module Cutter
  module WinGet
    class Draft
      def self.of(identifier, candidate, past)
        return new("package", candidate.first(identifier)) unless past

        new("version", candidate.after(past))
      end

      # @dynamic manifests
      attr_reader :manifests

      def initialize(kind, manifests)
        @kind = kind
        @manifests = manifests
      end

      def title(shown) = "New #{@kind}: #{shown}"

      def to_s = @manifests.map { |name, text| "#{name}:\n\n#{Issues::Literal.new(text.chomp).block}" }.join("\n\n")
    end
  end
end
