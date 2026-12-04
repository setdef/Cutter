# frozen_string_literal: true

module Cutter
  module CommandLine
    class Answers
      def initialize(changelog, packages, no_input)
        @changelog = changelog
        @packages = packages
        @no_input = no_input
      end

      # @dynamic changelog, packages
      attr_reader :changelog, :packages

      def no_input? = @no_input
    end
  end
end
