# frozen_string_literal: true

require_relative "run_cut"

module Cutter
  class TestedCut < RunCut
    def candidates(step)
      # A build of this run would carry the version before of a project whose
      # files don't state the next one.
      behind, stating = previewed.partition(&:behind?)
      leave(behind.map(&:tag).join(", "), step) if behind.any?
      unheld(stating, step)
    end

    private

    def leave(tags, step)
      step.summarize("The version files at #{ran[0, 7]} don't all state #{tags}, and tag-tested-commits-only is " \
                     "true, so the run of a later commit that states it builds and releases it.")
    end
  end
end
