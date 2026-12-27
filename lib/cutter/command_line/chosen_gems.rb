# frozen_string_literal: true

require_relative "../prose"
require_relative "refusal"

module Cutter
  module CommandLine
    class ChosenGems
      def initialize(gems, names)
        @gems = gems
        @names = names
      end

      def to_a = @names.empty? ? @gems : @names.uniq.map { named(it) }

      private

      def named(name)
        @gems.find { it.name == name } ||
          raise(Refusal, "no release has a gem #{name}; the newest have #{Prose.list(@gems.map(&:name))}")
      end
    end
  end
end
