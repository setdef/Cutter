# frozen_string_literal: true

require_relative "named_trunk"
require_relative "tag_check"

module Cutter
  class ReleaseBranch < TagCheck
    def initialize(github, tag, commit)
      super(github, tag)
      @commit = commit
      @found = nil
    end

    def problem
      trunk = tag.branches.trunk
      return if name == trunk

      # A patch may be on its release line, whose record goes to the mainline
      # branch too.
      NamedTrunk.new(github, trunk).missing("Cutter releases nothing") || off_branch
    end

    def name
      # In an array, since nil is an answer to keep too.
      (@found ||= [tag.release_branches.find { github.on_branch?(@commit, it) }]).first
    end

    def line? = name == tag.release_branch

    private

    def off_branch = ("#{tag} points at #{@commit[0, 7]}, which is #{tag.off_branch}" unless name)
  end
end
