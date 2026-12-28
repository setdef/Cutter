# frozen_string_literal: true

require_relative "../cutter_commit"

module Cutter
  module BuildCop
    class Commit
      # The subject of a revert: a Conventional Commits `revert` commit's, as
      # the build cop writes one, or git's own.
      REVERT = /\A(?:revert(?:\([^)]*\))?!?:|Revert ")/
      # The line git, and the build cop, write in a revert's body.
      REVERTED = /^This reverts commit (\h{40})\b/
      # Why a commit with that line is never reverted, whatever its subject.
      MAY_REVERT = "it may be a revert, since its message has a line `This reverts commit SHA.`"

      # What Cutter's commit for a release says of the run that made it.
      MAKER = %r{^(\S+/actions/runs/\d+) made this commit\.$}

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

      def named = @message.scan(REVERTED).flatten

      def names?(other) = named.include?(other.sha)

      def maker = @message[MAKER, 1].to_s

      def maker_id = maker[/\d+\z/].to_i

      def version_base = (parent if @parents.one? && CutterCommit::VERSION.match?(subject))

      def released_tags = CutterCommit.new(subject).released_tags

      def refusal
        return "it is a merge commit" if @parents.size > 1
        return "it is a revert" if REVERT.match?(subject)

        CutterCommit.new(subject).refusal || (MAY_REVERT if named.any?)
      end
    end
  end
end
