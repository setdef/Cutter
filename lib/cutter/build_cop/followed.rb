# frozen_string_literal: true

require_relative "trials"

module Cutter
  module BuildCop
    class Followed
      # @dynamic workflow
      attr_reader :workflow

      def initialize(kind, workflow, runs, branches)
        @kind = kind
        @workflow = workflow
        @runs = runs
        @branches = branches
      end

      def names = @runs.keys

      def label = @kind::LABEL

      def branch(name, wait) = @runs[name]&.then { @kind.new(name, it, trials, wait) }

      def trials = @trials ||= Trials.new(@runs, self, @branches)
    end
  end
end
