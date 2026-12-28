# frozen_string_literal: true

require_relative "../series"
require_relative "standing_version"

module Cutter
  module BuildCop
    class KeptVersion
      def initialize(commit, maker, missing)
        @commit = commit
        @maker = maker
        @missing = missing
      end

      def decision(github)
        # GitHub may have failed after a tag, and the release isn't out then.
        outcome(github)&.rerun
      end

      def report(github)
        why = stuck(github)
        StandingVersion.new(@maker.branch, @commit, "", why) if why
      end

      def taken_back(_cause)
        # People may have the version, or another repository made it.
        nil
      end

      private

      def outcome(github)
        run = @maker.listed
        @maker.outcome(run, github) if run&.ended?
      end

      def stuck(github)
        return (unfinished if outcome(github)&.spent?) if @missing.empty?
        return unmade unless @maker.here?

        unfinished unless @maker.going?(github)
      end

      def named = StandingVersion.named(@commit)

      def unmade = "#{named} isn't out, and none of this repository's runs made it: revert it yourself."

      def unfinished
        "#{named} has a tag, and the run that made it, #{@commit.maker}, didn't finish the release: run the failed " \
          "jobs of that run again, or its `release` job when none failed."
      end
    end
  end
end
