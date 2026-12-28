# frozen_string_literal: true

module Cutter
  class Ancestry
    def initialize(github, commit)
      @github = github
      @commit = commit
      @places = {}
    end

    # @dynamic commit
    attr_reader :commit

    def holds?(other) = @github.in_history?(other, @commit)

    def before?(other)
      # A tag on the commit itself, such as a tag pushed again with the
      # right version, comes before it in no history.
      !at?(other) && place(other) == :before
    end

    private

    def at?(other) = other == @commit

    def place(other) = @places.fetch(other) { @places[other] = @github.place(other, @commit) }
  end
end
