# frozen_string_literal: true

require_relative "../series"
require_relative "blame"
require_relative "revert"
require_relative "revert_message"
require_relative "verbatim"

module Cutter
  module BuildCop
    class TakeBack < Revert
      def initialize(failure, commit, version, clone)
        super(failure, Blame.new(commit, ""), clone)
        @version = version
      end

      def message = RevertMessage.new(blame, failure).to_s

      def summary
        said("#{failure.red_jobs.again}, so Cutter takes back #{made}, and tests the branch without it before it " \
             "blames any other commit. The version number stays free.")
      end

      def conflicts = clone.revert(commit, message)

      def conflicting(paths)
        shown = Series.new(paths.map { Verbatim.new(it).to_s })
        "Cutter's commit #{blame.commit.short} for #{@version} has to go, and its revert conflicts in #{shown}: " \
          "revert it yourself."
      end

      private

      def made = "its commit for #{@version}"
    end
  end
end
