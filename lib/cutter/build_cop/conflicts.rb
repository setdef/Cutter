# frozen_string_literal: true

require_relative "blobs"
require_relative "conflicted_file"

module Cutter
  module BuildCop
    class Conflicts
      # How git's message for a conflict starts, and for one in the lines of a
      # file, which it calls `contents` in the kind and `content` in the text.
      CONFLICT = "CONFLICT ("
      IN_LINES = "CONFLICT (content"

      def initialize(git, answer)
        @git = git
        merged, *fields = answer.split("\0")
        @merged = merged.to_s
        # An empty field ends the list of the files that conflict.
        @stages = fields.take_while { !it.empty? }
        @messages = fields.drop(@stages.size)
      end

      def tree
        files = ConflictedFile.all(Blobs.new(@git), @stages)
        entries = files.filter_map(&:entry) if only_in_lines?
        written(entries) if entries && entries.size == files.size
      end

      private

      def only_in_lines?
        @stages.any? && @messages.none? { it.start_with?(CONFLICT) && !it.start_with?(IN_LINES) }
      end

      def written(entries)
        # git's merge holds every other file as the revert leaves it.
        @git.run(["read-tree", @merged])
        @git.bytes(%w[update-index -z --index-info], entries.join)
        @git.run(%w[write-tree]).strip
      end
    end
  end
end
