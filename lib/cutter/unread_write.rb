# frozen_string_literal: true

require_relative "version_write"

module Cutter
  class UnreadWrite < VersionWrite
    def initialize(preview, tag, stated, hold)
      super(preview, tag, stated)
      @hold = hold
    end

    def held(_commit, _github) = @hold
  end
end
