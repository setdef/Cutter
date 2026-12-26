# frozen_string_literal: true

require "cutter/github/error"

module RefusedPerPush
  # Makes a fake of GitHub answer the start of `per-push.yml` with a status,
  # and start any other workflow.
  WORKFLOW = "per-push.yml"

  def self.answer(fake, status, **state)
    Class.new(fake) do
      define_method(:start_workflow) do |workflow, branch|
        raise Cutter::GitHub::Rejected.answered("POST /dispatches", status) if workflow == WORKFLOW

        super(workflow, branch)
      end
    end.new(**state)
  end
end
