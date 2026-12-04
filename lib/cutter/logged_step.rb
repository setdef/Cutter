# frozen_string_literal: true

require_relative "runner_log"
require_relative "step"

module Cutter
  class LoggedStep < Step
    def initialize(env, out)
      super
      @log = RunnerLog.new(out)
    end

    def summarize(text)
      super
      @log.puts(text)
    end
  end
end
