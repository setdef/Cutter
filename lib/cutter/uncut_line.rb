# frozen_string_literal: true

require_relative "fix"
require_relative "release_line"

module Cutter
  class UncutLine < ReleaseLine
    def initialize(branch, tagged, version, kinds = Fix::KINDS.values)
      super(branch, tagged.commit, version, kinds)
      @tag = tagged.tag
    end

    # A line with no branch is its newest tag, and the push of the fixes
    # carried onto that tag cuts its branch.
    def ref = "refs/tags/#{@tag}"

    def head = tip

    def carried(fixes, tip) = "Cut #{self} from #{@tag} with #{fixes} carried onto it in #{tip}"
  end
end
