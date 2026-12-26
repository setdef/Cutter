# frozen_string_literal: true

module Cutter
  module BuildCop
    class Tested
      # @dynamic commits
      attr_reader :commits

      def initialize(pass, commits, how)
        @pass = pass
        @commits = commits
        @how = how
      end

      def start = @pass.commit

      def shas = [start, *@commits.map(&:sha)]

      def unbroken
        since = "since #{@pass}, #{@how}"
        @commits.empty? ? "It tested no commit #{since}." : "The commits it tested #{since}, undo one another."
      end
    end
  end
end
