# frozen_string_literal: true

module Cutter
  class Ancestry
    def initialize(github, commit)
      @github = github
      @commit = commit
      @earlier = {}
    end

    def after?(other) = other != @commit && @github.ancestor?(@commit, other)

    def holds?(other) = @github.in_history?(other, @commit)

    def before?(other)
      # A tag on the commit itself, such as a tag pushed again with the
      # right version, comes before it in no history.
      other != @commit && @earlier.fetch(other) { @earlier[other] = @github.ancestor?(other, @commit) }
    end
  end
end
