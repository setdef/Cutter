# frozen_string_literal: true

require "stringio"
require "support/step_environment"
require "cutter/logged_step"

module LoggedText
  private

  def logged(text)
    out = StringIO.new
    StepEnvironment.open { Cutter::LoggedStep.new(it, out).summarize(text) }
    out.string
  end
end
