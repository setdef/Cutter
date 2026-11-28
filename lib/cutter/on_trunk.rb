# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class OnTrunk < TagCheck
    def initialize(github, tag, commit)
      super(github, tag)
      @commit = commit
    end

    def problem
      return if github.on_branch?(@commit, "trunk")

      "#{tag} points at #{@commit[0, 7]}, which is on no branch Cutter releases from"
    end
  end
end
