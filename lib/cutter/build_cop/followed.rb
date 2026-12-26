# frozen_string_literal: true

require_relative "trials"

module Cutter
  module BuildCop
    class Followed
      # @dynamic workflow
      attr_reader :workflow

      def initialize(kind, workflow, runs)
        @kind = kind
        @workflow = workflow
        @runs = runs
      end

      def names = @runs.keys

      def label = @kind::LABEL

      def branch(name, github, wait) = @runs[name]&.then { @kind.new(name, it, trials(github), wait) }

      def trials(github)
        # The branches share one answer of GitHub's about the `bisect/` branches.
        @trials ||= Trials.new(@runs, github, self)
      end
    end
  end
end
