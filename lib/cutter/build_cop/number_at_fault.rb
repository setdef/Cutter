# frozen_string_literal: true

require_relative "../series"
require_relative "clear"
require_relative "verbatim"

module Cutter
  module BuildCop
    class NumberAtFault < Clear
      def initialize(branch, red, tags)
        # The branch is green, and what broke it was Cutter's commit alone, such
        # as by a version number that a test doesn't expect.
        shown = Verbatim.new(branch)
        super(branch, "#{shown} passes its tests without Cutter's commit for #{Series.new(tags)}, and fails them " \
                      "with it. #{red} says which jobs failed. Put right what the version number, the changelog's " \
                      "heading, or your record-command broke, and push. Cutter releases nothing until then.")
      end

      def action = "report"

      def stops? = true
    end
  end
end
