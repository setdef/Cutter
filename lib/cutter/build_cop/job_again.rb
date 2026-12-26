# frozen_string_literal: true

require_relative "passes"
require_relative "verbatim"

module Cutter
  module BuildCop
    class JobAgain
      def initialize(shown, commit, wanted)
        @run = shown.run
        @commit = commit
        # A job that the newest attempt didn't pass is among its failed jobs.
        @pass = Passes.new(shown.newest.passed).of(wanted)
      end

      def to_s
        pass = @pass
        "runs #{pass ? Verbatim.new(pass.to_s) : 'the failed jobs'} again at the commit before, #{@commit}, in #{@run}"
      end

      def take(hands)
        pass = @pass
        pass ? hands.rerun_job(pass) : hands.rerun(@run)
      end
    end
  end
end
