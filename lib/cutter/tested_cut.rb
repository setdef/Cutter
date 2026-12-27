# frozen_string_literal: true

require_relative "run_cut"

module Cutter
  class TestedCut < RunCut
    def candidates(step)
      # A build of this run would carry the version before.
      behind = previewed.select(&:behind?).map(&:tag)
      return super if behind.empty?

      step.summarize("The version files at #{ran[0, 7]} don't all state #{behind.join(', ')}, and " \
                     "tag-tested-commits-only is true, so the run of a later commit that states it builds and " \
                     "releases it.")
      []
    end
  end
end
