# frozen_string_literal: true

require_relative "../series"
require_relative "clear"
require_relative "revert_message"

module Cutter
  module BuildCop
    class TakeBack < Clear
      def initialize(branch, commit, cause, clone)
        version = Series.new(commit.released_tags.to_a)
        super(branch, "Cutter takes back its commit for #{version}, and tests the branch without it. " \
                      "#{cause.why} The version number stays free.")
        @made = commit
        @cause = cause
        @clone = clone
      end

      def action = "revert"

      def commit = @made.sha

      def run = @cause.run

      def acts? = true

      def stops?
        # Without a push, the version isn't tried again, so a person hears of it.
        @cause.stops
      end

      def conflicts = @clone.revert(commit, RevertMessage.new(@made, @cause.note).to_s)

      def take(hands) = hands.revert(@clone)
    end
  end
end
