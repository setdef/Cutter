# frozen_string_literal: true

require "English"
require_relative "trial_branch"
require_relative "../github/error"

module Cutter
  module BuildCop
    class BarredBranch < TrialBranch
      # @dynamic barrier
      attr_reader :barrier

      def initialize(commit, branches, barrier, app)
        super(commit, branches)
        @barrier = barrier
        @app = app
      end

      def shown = @app ? "#{super} (with the GitHub App's token where GitHub refuses the run's)" : super

      def caveat
        return super if @app

        " #{@barrier}, so GitHub may refuse the run's token that branch, and the build cop then leaves the " \
          "commits to a person."
      end

      private

      def push(github)
        # GitHub takes the branch from the run's token where each of the
        # commit's workflow files is at the tip of some branch.
        super
      rescue GitHub::Rejected
        error = GitHub::Error.caught
        raise error unless @app && error.forbidden?

        push_with_app(github)
      end

      def push_with_app(github)
        github.create_branch_with_app(to_s, commit)
      rescue GitHub::Rejected
        raise GitHub::AppRejected.new($ERROR_INFO.to_s, status: GitHub::Error.caught.status)
      end
    end
  end
end
