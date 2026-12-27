# frozen_string_literal: true

module Cutter
  module ReleasesBefore
    def previous = @history.latest

    def released = @history.latest_released

    def written
      # A version commit that no branch holds comes before this commit, though
      # this one's files may not have its version yet. The commit that records a
      # release brings it, so a changelog that does saves asking GitHub.
      earlier = @history.earlier
      earlier.find { @changelog.released?(it.version) || earlier.reached?(it) }
    end
  end
end
