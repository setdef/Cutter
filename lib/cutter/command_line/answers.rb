# frozen_string_literal: true

module Cutter
  module CommandLine
    class Answers
      def initialize(changelog, packages, workflow, no_input)
        @changelog = changelog
        @packages = packages
        @workflow = workflow
        @no_input = no_input
      end

      # @dynamic changelog, packages, workflow
      attr_reader :changelog, :packages, :workflow

      def no_input? = @no_input
    end
  end
end
