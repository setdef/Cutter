# frozen_string_literal: true

require_relative "guards"
require_relative "trials"

module Cutter
  module BuildCop
    class Workflows
      # @dynamic batched
      attr_reader :batched

      def initialize(batched, per_push)
        @batched = batched
        @per_push = per_push
      end

      def all = [@batched, @per_push].compact

      def guards(github, since, guarded)
        batches = github.runs(@batched, since)
        pushes = @per_push&.then { github.runs(it, since) } || {}
        Guards.new(guarded, Trials.new(batches, github)).of(batches, pushes)
      end

      def to_s = all.join(" or ")
    end
  end
end
