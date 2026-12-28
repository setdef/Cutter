# frozen_string_literal: true

require_relative "../command_line/relayed"

module Cutter
  module NpmAccount
    class Setup
      def initialize(candidate, workflow, placeholders, publishers)
        @candidate = candidate
        @workflow = workflow
        @placeholders = placeholders
        @publishers = publishers
      end

      def package = @candidate.name

      def todo = known? ? "have #{trust}" : "put a placeholder on npm, and have #{trust}"

      def run
        CommandLine::Relayed.told do
          return (@placeholders.put(package) unless known?) || @publishers.settle(package)
        end
      end

      def renewed? = @publishers.renewed?(package)

      def done = "npm trusts #{@workflow.name} to publish it"

      private

      def known? = @candidate.known?

      def trust = "npm trust #{@workflow.name} to publish it"
    end
  end
end
