# frozen_string_literal: true

require_relative "hold"
require_relative "release_concerns"
require_relative "version_stand"

module Cutter
  class BlockedVersion
    def initialize(tag, stated)
      @tag = tag
      @stated = stated
      @stand = VersionStand.new(tag, stated)
    end

    # @dynamic stand
    attr_reader :stand

    def problem(commit)
      # A version a person raised past the preview is theirs, and no run
      # lowers it.
      @stand.unwritable(commit[0, 7].to_s) || (Hold.notice(@stand.ahead_said(commit)) if @stand.ahead?)
    end
  end
end
