# frozen_string_literal: true

require_relative "per_push_concern"

module Cutter
  class PerPushStart
    def initialize(workflow, branch)
      @workflow = workflow
      @branch = branch
    end

    def tell(step) = step.summarize(message)

    def concerns = []

    def cleared = [PerPushConcern.key(@branch)]

    def said = [:summary, message]

    def released? = false

    private

    # @dynamic workflow, branch
    attr_reader :workflow, :branch

    def message = "Started #{workflow} on #{branch}."
  end

  class FailedPerPushStart < PerPushStart
    def initialize(workflow, branch, error)
      super(workflow, branch)
      @error = error
    end

    def tell(step) = step.note(message, message)

    def concerns
      # A 4xx that asking again doesn't change is what every later run gets,
      # so a person hears of it.
      @error.repeats? ? [PerPushConcern.of(workflow, branch, message)] : []
    end

    def cleared = []

    def said = [:warning, message]

    private

    def message
      "#{workflow} did not start on #{branch}: #{@error}; the build cop judges the next push there by the CI " \
        "workflow's runs"
    end
  end
end
