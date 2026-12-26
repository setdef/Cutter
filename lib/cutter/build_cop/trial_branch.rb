# frozen_string_literal: true

require "English"
require_relative "../github/error"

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

      def delete(github)
        return unless there?

        github.delete_branch(to_s)
        @branches.deleted(to_s)
      end

      class WithApp < TrialBranch
        def shown = "#{super} with the GitHub App's token"

        private

        def push(github)
          github.create_branch_with_app(to_s, commit)
        rescue GitHub::Rejected
          raise GitHub::AppRejected.new($ERROR_INFO.to_s, status: GitHub::Error.caught.status)
        end
      end

      private

      # @dynamic commit
      attr_reader :commit

      def push(github) = github.create_branch(to_s, @commit)
    end
  end
end
