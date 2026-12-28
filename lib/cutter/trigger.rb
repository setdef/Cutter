# frozen_string_literal: true

module Cutter
  class Trigger
    # The events whose runs Cutter releases for, and judges branches and
    # commits by.
    EVENTS = %w[push workflow_dispatch].freeze

    def initialize(env)
      @env = env
    end

    def admit(passed:, stopped:)
      return passed.call("This run releases nothing, since its event is #{event}.") unless EVENTS.include?(event)

      refusal = tag_refusal if tag?
      refusal ? stopped.call(refusal) : yield
    end

    private

    def event = @env.fetch("GITHUB_EVENT_NAME")

    def name = @env.fetch("GITHUB_REF_NAME")

    def tag? = @env.fetch("GITHUB_REF_TYPE") == "tag"

    def tag_refusal
      return if event == "push"

      "#{name} is released by a push of its tag, not by #{event}; push the tag, or rerun the run its push started"
    end
  end
end
