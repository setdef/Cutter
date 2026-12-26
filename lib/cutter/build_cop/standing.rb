# frozen_string_literal: true

module Cutter
  module BuildCop
    class Standing
      def initialize(reverts, commits = [])
        @reverts = reverts
        @commits = commits
      end

      def after(commit)
        undone = @commits.select { @reverts.of?(commit, it) }
        Standing.new(@reverts, undone.empty? ? [*@commits, commit] : @commits - undone)
      end

      def revert_among(later) = later.find { |commit| @commits.any? { @reverts.of?(commit, it) } }

      def to_a = @commits
    end
  end
end
