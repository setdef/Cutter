# frozen_string_literal: true

module Cutter
  class CutTree
    def initialize(cut, files, tag)
      @cut = cut
      @files = files
      @tag = tag
    end

    def problem
      # A project whose files stated the version at the run's commit has no
      # line in the cut commit.
      @cut.problem || (@files.problem unless @cut.writes?(@tag))
    end
  end
end
