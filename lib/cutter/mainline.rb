# frozen_string_literal: true

module Cutter
  class Mainline
    def initialize(github, base, tip)
      @github = github
      @base = base
      @tip = tip
    end

    def commits = first_parents(@github.commits(@base, @tip).to_h { [it.sha, it] }).reverse

    private

    def first_parents(after)
      # A merge is one change to the branch, so the code a merge brings
      # counts beside the entry it brings, whatever commit has each.
      Enumerator.produce(@tip) { after.fetch(it).parent }.take_while { after.key?(it) }.filter_map { after[it] }
    end
  end
end
