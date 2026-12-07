# frozen_string_literal: true

require_relative "hold"

module Cutter
  class NoUntaggedRelease
    # A run releases its commit only when it can tell that its build
    # carries the version, so a run with nothing to release this way holds
    # nothing, and says nothing.
    QUIET = Hold.new("", :quiet)

    def release(_step, _err) = QUIET
  end
end
