# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module NpmAccount
    class Chosen
      def self.of(package)
        fault = package.closed
        raise CommandLine::Refusal, fault if fault

        new([*package.needs, package.name])
      end

      def self.all(chosen) = new(chosen.flat_map(&:names).uniq)

      def initialize(names, note = nil)
        @names = names
        @note = note
      end

      # @dynamic names, note
      attr_reader :names, :note

      def from(place) = Chosen.new(@names, "The packages are those of #{place}.")
    end
  end
end
