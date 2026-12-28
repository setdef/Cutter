# frozen_string_literal: true

require_relative "hold"

module Cutter
  class UnbuiltTag
    def initialize(tagged, built)
      @tag = tagged.tag
      @commit = tagged.commit
      @built = built
    end

    def problem
      # An earlier try may have left the tag on another version commit, and
      # somebody may have pushed it on the run's commit. Neither has the
      # files that the run built.
      Hold.notice(said) unless @commit == @built
    end

    private

    def said
      "#{@tag} points at #{@commit[0, 7]}, which this run didn't build, so it leaves the release to the run that " \
        "does: when that one stops, a later commit's run releases the changes"
    end
  end
end
