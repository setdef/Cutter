# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "per_push_workflow"

module Cutter
  class CallerWorkflows
    def self.of(env, github) = new(CallerWorkflow.file(env), PerPushWorkflow.of(env, github))

    def initialize(batched, per_push)
      @batched = batched
      @per_push = per_push
    end

    # @dynamic batched, per_push
    attr_reader :batched, :per_push
  end
end
