# frozen_string_literal: true

require_relative "../branch_name"
require_relative "../branch_names"

module Cutter
  module CommandLine
    class LocalTrunk
      def initialize(branches)
        @branches = branches
        @defaults = BranchNames.new
      end

      def settings
        # A clone that has a branch of the default name needs no key, and one
        # that leaves more than one answer gets none: a wrong name would send
        # the build cop's reverts to another branch.
        names = candidates
        name = names.find { it == @branches.default } || (names.first if names.one?)
        name && !names.include?(@defaults.trunk) ? { "trunk" => name } : {}
      end

      private

      def candidates = @branches.names.reject { it == @defaults.stable || BranchName.new(it).problem }
    end
  end
end
