# frozen_string_literal: true

require_relative "../github/error"

module Cutter
  module Issues
    class Failure
      GRANT = "grant issues: write to the job that calls this workflow, and turn issues on in the repository's settings"
      UNTOLD = "Cutter can't file an issue for what this run left undone, so the run fails"

      def initialize(step, error)
        @step = step
        @error = error
      end

      def after(concerns) = concerns.empty? ? unread : untold

      def unread
        # With nothing to file, a run that can't read its issues has only
        # issues to close, which a later run closes as well.
        @step.warning("#{@error}; Cutter can't read its issues to close any#{advice}")
        0
      end

      def untold
        # The run fails, so that what it left undone isn't lost.
        @step.error("#{@error}; #{UNTOLD}#{advice}")
        1
      end

      private

      def advice
        # Granting the permission or turning issues on puts right only an
        # answer that says the token may not use the repository's issues, or
        # that they are turned off; any other failure, such as an outage, is
        # no cause for a change of setup.
        GitHub::Error.access_refused?(@error) ? "; #{GRANT}" : ""
      end
    end
  end
end
