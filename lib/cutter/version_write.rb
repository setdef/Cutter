# frozen_string_literal: true

require_relative "blocked_version"
require_relative "later_tag"
require_relative "stated_files"
require_relative "tagged"
require_relative "tip_file"

module Cutter
  class VersionWrite
    def initialize(preview, tag, stated)
      @preview = preview
      @tag = tag
      @blocked = BlockedVersion.new(tag, stated)
      @stand = @blocked.stand
    end

    # @dynamic preview, tag
    attr_reader :preview, :tag

    def needed? = @stand.needed?

    def held(commit, github)
      @blocked.problem(commit) || LaterTag.new(@preview.news, Tagged.new(@tag, commit)).problem(github)
    end

    def reverted(branch_hold) = branch_hold.of_version(@preview.project, @tag)

    def to_s = @stand.to_s

    def stated_at?(checkout) = TipFiles.new(checkout, @stand.files).states?(Version.parse(@tag.version.to_s))

    def write(checkout)
      tip = TipFiles.new(checkout, @stand.files)
      # A later commit that changed the files has a run of its own, which
      # decides what they state, so an older run never writes back a lower
      # version, or one a person wrote.
      return if tip.versions != @stand.versions

      tip.write(Version.parse(@tag.version.to_s))
      self
    end
  end
end
