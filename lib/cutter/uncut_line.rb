# frozen_string_literal: true

require_relative "fix"
require_relative "release_line"

module Cutter
  class UncutLine < ReleaseLine
    def initialize(branch, tagged, version, kinds = Fix::KINDS.values)
      super(branch, tagged.commit, version, kinds)
      @tag = tagged.tag
    end

    def ref = "refs/tags/#{@tag}"

    def head = tip

    def verdict(_github, _workflow)
      # The branch has no CI run to ask, so the line starts from its newest
      # tag as from a tip that passed.
      :passed
    end

    def carried(fixes, tip) = "Cut #{self} from #{@tag} with #{fixes} carried onto it in #{tip}"
  end
end
