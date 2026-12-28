# frozen_string_literal: true

require_relative "../command_line/relayed"

module Cutter
  module NpmAccount
    class Setup
      def initialize(package, workflow, firsts, publishers)
        @package = package
        @workflow = workflow
        # What publishes the first version, for a package that npm lacks.
        @firsts = firsts
        @publishers = publishers
      end

      # @dynamic package
      attr_reader :package

      def todo
        trust = "have npm trust #{@workflow.name} to publish"
        firsts = @firsts
        firsts ? "publish #{firsts.version(package)}, and #{trust} the next ones" : "#{trust} it"
      end

      def run
        CommandLine::Relayed.told { return @firsts&.put(package) || @publishers.settle(package) }
      end

      def renewed? = @publishers.renewed?(package)

      def done = "npm trusts #{@workflow.name} to publish it"
    end
  end
end
