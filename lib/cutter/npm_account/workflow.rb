# frozen_string_literal: true

module Cutter
  module NpmAccount
    class Workflow
      def initialize(repository, job)
        @repository = repository
        @name = job.workflow
        @environment = job.environment
      end

      # @dynamic repository, name
      attr_reader :repository, :name

      def to_s = "#{@repository} and its workflow #{@name}"

      def to_a = [@repository, @name, @environment]

      def options
        words = ["--repository", @repository, "--file", @name]
        @environment.empty? ? words : [*words, "--environment", @environment]
      end
    end
  end
end
