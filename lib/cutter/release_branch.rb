# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class ReleaseBranch < TagCheck
    def initialize(github, tag, commit)
      super(github, tag)
      @commit = commit
      @found = nil
    end

    def problem
      "#{tag} points at #{@commit[0, 7]}, which is #{tag.off_branch}" unless name
    end

    def name
      # In an array, since nil is an answer to keep too.
      (@found ||= [tag.release_branches.find { github.on_branch?(@commit, it) }]).first
    end
  end
end
