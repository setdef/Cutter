# frozen_string_literal: true

module Cutter
  class Ancestry
    def initialize(github, commit)
      @github = github
      @commit = commit
      @places = {}
    end

    def at?(other) = other == @commit

    def after?(other) = !at?(other) && @github.ancestor?(@commit, other)

    def holds?(other) = @github.in_history?(other, @commit)

    def before?(other)
      # A tag on the commit itself, such as a tag pushed again with the
      # right version, comes before it in no history.
      !at?(other) && place(other) == :before
    end

    def over?(other) = place(other) == :over

    private

    def place(other) = @places.fetch(other) { @places[other] = @github.place(other, @commit) }
  end
end
