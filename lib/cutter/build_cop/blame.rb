# frozen_string_literal: true

module Cutter
  module BuildCop
    class Blame
      def self.alone(commit, among:)
        set_aside = " that none of the others undoes" if among.size > 1
        new(commit, "#{commit.short} is the only commit it tested since the last passing run#{set_aside}")
      end

      # @dynamic commit, note
      attr_reader :commit, :note

      def initialize(commit, why, note = "")
        @commit = commit
        @why = why
        @note = note
      end

      def with(more, note = "") = Blame.new(@commit, "#{@why}#{more}", note)

      def to_s = @why
    end
  end
end
