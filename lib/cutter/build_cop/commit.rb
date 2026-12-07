# frozen_string_literal: true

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
      # The subject of the commit with which Cutter's release workflow records
      # a release in the changelog: of a project's tag, or of a package's,
      # whose tag prefix comes before the `v`.
      RECORD = %r{\Achore: record [\w.@/-]*v(?<version>\d+\.\d+\.\d+) in the changelog\z}
      # A tag: a package's has its tag prefix before the `v`.
      TAG = %r{[\w.@/-]*v\d+\.\d+\.\d+}
      # The subject of the commit with which Cutter's release workflow writes
      # the versions it releases into a project's version files: one tag, or
      # the tags of several packages, each after a comma and a space.
      VERSION = /\Achore: write #{TAG}(?:, #{TAG})* into the version files\z/
      # Why the build cop leaves each of these commits to a person.
      KEPT = {
        RECORD => "it is the commit that records a release in the changelog",
        VERSION => "it is the commit that writes a version into the version files, and a person puts the cause " \
                   "right, in the version-files declarations or in what the version broke"
      }.freeze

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

      def refusal
        return "it is a merge commit" if @parents.size > 1
        return "it is a revert" if REVERT.match?(subject)

        kept = KEPT.find { |subjects, _| subjects.match?(subject) }
        return kept.last if kept

        MAY_REVERT if named.any?
      end
    end
  end
end
