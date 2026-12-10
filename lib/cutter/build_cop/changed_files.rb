# frozen_string_literal: true

module Cutter
  module BuildCop
    class ChangedFiles
      # GitHub's endpoint for a commit lists "up to a limit of 3000 files"
      # (https://docs.github.com/en/rest/commits/commits, API version
      # 2026-03-10). Its answer for a commit that changes more has no field
      # that says it left files out, so a list of this many files can't rule
      # out that a file it lacks is the one a caller looks for.
      LIMIT = 3000

      # The limit as a sentence writes it.
      SHOWN = LIMIT.to_s.sub(/(\d)(\d{3})\z/, '\1,\2').freeze

      # @dynamic paths
      attr_reader :paths

      def initialize(paths, listed: paths.size)
        @paths = paths
        @listed = listed
      end

      def at_limit? = @listed >= LIMIT
    end
  end
end
