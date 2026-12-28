# frozen_string_literal: true

require_relative "comparison"
require_relative "repository_path"

module Cutter
  module GitHub
    module Comparisons
      def ancestor?(commit, descendant) = place(commit, descendant) == :before

      def place(commit, other) = Comparison.new(compared(commit, other).json).place

      def in_history?(commit, descendant) = Comparison.new(compared(commit, descendant).json).reached?

      def on_branch?(commit, branch) = contains?(branch, commit)

      def contains?(head, commit)
        # GitHub answers 404 for a branch or a commit the repository doesn't
        # have, such as a release branch nobody cut.
        found = compared(commit, head).found_json
        found ? Comparison.new(found).held? : false
      end

      private

      def compared(base, head)
        # One commit of the comparison is enough to read its status, and
        # fewer make a shorter answer.
        get("compare/#{base}...#{RepositoryPath.new(head)}?per_page=1")
      end
    end
  end
end
