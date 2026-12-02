# frozen_string_literal: true

module Cutter
  module BuildCop
    class Commit
      # The subject of a revert: a Conventional Commits `revert` commit's, as
      # the build cop writes one, or git's own.
      REVERT = /\A(?:revert(?:\([^)]*\))?!?:|Revert ")/
      # The line git, and the build cop, write in a revert's body.
      REVERTED = /^This reverts commit (\h{40})\b/
      # The subject of the commit with which Cutter's release workflow records
      # a release in the changelog: of a project's tag, or of a package's,
      # whose tag prefix comes before the `v`.
      RECORD = %r{\Achore: record [\w.@/-]*v\d+\.\d+\.\d+ in the changelog\z}

      # @dynamic sha, message
      attr_reader :sha, :message

      def initialize(sha:, message:, parents:)
        @sha = sha
        @message = message
        @parents = parents
      end

      def subject = @message.lines.first.to_s.chomp

      def short = @sha[0, 7].to_s

      def parent = @parents.first.to_s

      def reverts?(other) = reverted.include?(other.sha)

      def paired?(other) = reverts?(other) || other.reverts?(self)

      def refusal
        return "it is a merge commit" if @parents.size > 1
        return "it is a revert" if REVERT.match?(subject) || reverted.any?

        "it is the commit that records a release in the changelog" if RECORD.match?(subject)
      end

      private

      def reverted = @message.scan(REVERTED).flatten
    end
  end
end
