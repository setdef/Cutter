# frozen_string_literal: true

require_relative "later_hunks"
require_relative "reverted_text"

module Cutter
  module BuildCop
    class FileVersions
      # The stages git lists a file's versions under: the merge's base, which
      # is the reverted commit's, the branch's, and the one from before the
      # commit.
      COMMIT = "1"
      BRANCH = "2"
      PARENT = "3"

      def initialize(blobs, stages)
        @blobs = blobs
        @stages = stages
      end

      def reverted
        return unless @stages.size == 3

        text = RevertedText.new(hunks(PARENT, COMMIT), LaterHunks.new(hunks(COMMIT, BRANCH)))
        @blobs.store(text.lines(lines(PARENT), lines(BRANCH))) if text.whole?
      end

      private

      def hunks(from, to) = @blobs.hunks(@stages.fetch(from), @stages.fetch(to))

      def lines(stage) = @blobs.lines(@stages.fetch(stage))
    end
  end
end
