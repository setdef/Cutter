# frozen_string_literal: true

require_relative "changelog_call"

module Cutter
  class PrereleaseCall < ChangelogCall
    def initialize(news, changes)
      super
      @numbering = news
    end

    def version = due? ? @numbering.next_prerelease(called) : called

    private

    def due?
      # From 1.0.0 on, a call for a new major version calls for its next
      # pre-release instead. Before 1.0.0, a breaking entry raises the minor
      # number, as without the setting.
      before = previous
      before&.stable? ? !called.same_major?(before) : false
    end
  end
end
