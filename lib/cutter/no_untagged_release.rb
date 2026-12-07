# frozen_string_literal: true

require_relative "hold"

module Cutter
  class NoUntaggedRelease
    # A run releases its commit only when it can tell that its build
    # carries the version, so a run with nothing to release this way holds
    # nothing, and says nothing.
    QUIET = Hold.new("", :quiet)

    def self.several(previews)
      tags = previews.filter_map(&:releasable)
      return new if tags.empty?

      new(Hold.notice("a run for trunk releases no package while the packages input lists two or more, since its " \
                      "outputs and its record step hold one release: push the tag of the package you release, such " \
                      "as #{tags.fetch(0)}"))
    end

    def initialize(hold = QUIET)
      @hold = hold
    end

    def release(_step, _err) = @hold
  end
end
