# frozen_string_literal: true

module Cutter
  module NpmAccount
    class Workflow
      def initialize(repository, job)
        @repository = repository
        @name = job.workflow
        @environment = job.environment
        @artifact = job.given("with", "artifact")
      end

      # @dynamic repository, name, artifact
      attr_reader :repository, :name, :artifact

      def to_s = "#{@repository} and its workflow #{@name}"

      def to_a = [@repository, @name, @environment]

      def options
        ["--repository", @repository, "--file", @name, "--environment", @environment]
      end
    end
  end
end
