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

    def misplaced(paths)
      fault = paths.problem(behind) or return

      message = "#{@stand}, and #{fault}, so Cutter can't write #{@tag.version} into them in a commit that no branch " \
                "holds, and releases nothing: put the version-files setting right"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.release(@tag, message)])
    end

    def behind = @stated.other_than(Version.parse(@tag.version.to_s)).filter_map(&:path).uniq
  end
end
