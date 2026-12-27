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
      # An earlier try left the tag on a version commit, and the files of a
      # run that built that one's parent may state the version before.
      Hold.notice(said) unless @commit == @built
    end

    private

    def said
      short = @commit[0, 7]
      "#{@tag} points at #{short}, which this run didn't build, so the run of #{short} releases it, unless that run " \
        "stops, and then a later commit's run releases the changes"
    end
  end
end
