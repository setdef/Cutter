# frozen_string_literal: true

module Cutter
  class Holds
    def initialize(holds)
      # A hold of the whole run, such as workflow files that differ, is the
      # same for each package, and is said once.
      @holds = holds.uniq(&:said)
    end

    def parts = @holds

    def tell(step)
      @holds.each { it.tell(step) { nil } }
      # A run that released any package has no earlier release to finish.
      yield unless @holds.any?(&:released?)
    end

    def settle(desk)
      desk.settle(@holds.flat_map(&:concerns).uniq(&:title), @holds.flat_map(&:cleared).uniq, 0)
    end
  end
end
