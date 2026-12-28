# frozen_string_literal: true

require_relative "../branch_versions"
require_relative "held_revert"
require_relative "kept_version"
require_relative "maker"
require_relative "take_back_cause"
require_relative "untagged_version"

module Cutter
  module BuildCop
    class OwnCommit
      def initialize(guarded, github, clones)
        @guarded = guarded
        @github = github
        @clones = clones
        @versions = BranchVersions.new(github, guarded.name)
      end

      def first
        # What a person has to do about a version keeps no other step back.
        version&.decision(@github) || last(yield)
      end

      def held(failure)
        # The failed run tested Cutter's commit, and the branch has it no more.
        revert = @versions.own.revert_among(failure.later)
        HeldRevert.new(failure, revert).decision if revert
      end

      def before(failure, blame)
        # The version has the commit at fault in it, so it isn't to come out,
        # whatever its run still does.
        made = version if @versions.unfinished_over(blame.commit)
        made&.taken_back(TakeBackCause.blamed(failure, blame))
      end

      class PerPush < OwnCommit
        def first = yield

        def held(_failure)
          # The per-push run of a commit never tested Cutter's.
          nil
        end
      end

      private

      def last(step) = step.acts? || step.pending? ? step : version&.report(@github) || step

      def version
        commit = @versions.newest
        @version ||= of(commit, @versions.own.missing(commit)) if commit
      end

      def of(commit, missing)
        maker = Maker.new(@guarded, commit, @clones)
        # The tag of a version that is out stays, and so does its commit. A fork
        # has the commits of the repository that it comes from.
        return UntaggedVersion.new(commit, maker) if missing == commit.released_tags && maker.here?

        KeptVersion.new(commit, maker, missing)
      end
    end
  end
end
