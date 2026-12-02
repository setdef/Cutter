# frozen_string_literal: true

module Cutter
  module BuildCop
    class Standing
      def initialize(commits = [])
        @commits = commits
      end

      def after(commit)
        undone = @commits.select { commit.reverts?(it) }
        Standing.new(undone.empty? ? [*@commits, commit] : @commits - undone)
      end

      def to_a = @commits
    end
  end
end
