# frozen_string_literal: true

module Cutter
  module BuildCop
    class TrialBranch
      # The start of the name of each branch the build cop pushes to try a
      # commit.
      PREFIX = "bisect/"

      def initialize(commit, branches)
        @commit = commit
        @branches = branches
      end

      def self.name(commit) = "#{PREFIX}#{commit}"

      def there? = @branches.there?(to_s)

      def claimed?(owner) = @branches.claimed?(to_s, owner)

      def to_s = TrialBranch.name(@commit)

      def short = @commit[0, 7].to_s

      def place = "on `#{self}`, which tests #{short}"

      def shown = "`#{self}`"

      def tried = "tries the commit before, #{short}: it pushes #{shown} and starts the workflow there"

      def create(github)
        return if there?

        push(github)
        @branches.created(to_s)
      end

      def stop(github, runs) = @branches.stop(github, runs)

      def delete(github)
        return unless there?

        github.delete_branch(to_s)
        @branches.deleted(to_s)
      end

      def caveat = ""

      def barrier = nil

      private

      # @dynamic commit
      attr_reader :commit

      def push(github) = github.create_branch(to_s, @commit)
    end
  end
end
