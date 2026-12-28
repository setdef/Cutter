# frozen_string_literal: true

require_relative "../series"
require_relative "blame"
require_relative "decision"
require_relative "revert_message"
require_relative "verbatim"

module Cutter
  module BuildCop
    class TakeBack < Decision
      def initialize(failure, commit, version, clone)
        super(failure)
        @made = commit
        @version = version
        @clone = clone
      end

      def action = "revert"

      def commit = @made.sha

      def message = RevertMessage.new(Blame.new(@made, ""), failure).to_s

      def summary
        said("#{failure.red_jobs.again}, so Cutter takes back its commit for #{@version}, and tests " \
             "#{failure.shown_branch} without it before it blames any other commit. The version number stays free.")
      end

      def conflicts = @clone.revert(commit, message)

      def conflicting(paths)
        shown = Series.new(paths.map { Verbatim.new(it).to_s })
        "Cutter's commit #{@made.short} for #{@version} has to go, and its revert conflicts in #{shown}: revert it " \
          "yourself."
      end

      def take(hands) = hands.revert(@clone)
    end
  end
end
