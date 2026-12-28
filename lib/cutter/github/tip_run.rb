# frozen_string_literal: true

module Cutter
  module GitHub
    class TipRun
      # What the conclusion of a tip's newest run that ended says of the tip.
      # Any other, as for a run GitHub canceled, says nothing of it.
      VERDICTS = { "success" => :passed, "failure" => :failed, "timed_out" => :failed,
                   "startup_failure" => :failed }.freeze

      def initialize(run)
        @run = run
      end

      def verdict
        return :untested if @run.empty?
        return :running unless @run["status"] == "completed"

        VERDICTS.fetch(@run["conclusion"].to_s, :untested)
      end
    end
  end
end
