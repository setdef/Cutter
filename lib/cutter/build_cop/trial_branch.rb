# frozen_string_literal: true

module Cutter
  module BuildCop
    class TrialBranch
      # The start of the name of each branch the build cop pushes to try a
      # commit.
      PREFIX = "bisect/"

      def initialize(commit, there)
        @commit = commit
        @there = there
      end

      def self.name(commit) = "#{PREFIX}#{commit}"

      def there? = @there

      def to_s = TrialBranch.name(@commit)

      def short = @commit[0, 7].to_s

      def place = "on `#{self}`, which tests #{short}"

      def shown = "`#{self}`"

      def create(github) = @there || push(github)

      def delete(github) = @there && github.delete_branch(to_s)

      class WithApp < TrialBranch
        def shown = "#{super} with the GitHub App's token"

        private

        def push(github) = github.create_branch_with_app(to_s, commit)
      end

      private

      # @dynamic commit
      attr_reader :commit

      def push(github) = github.create_branch(to_s, @commit)
    end
  end
end
