# frozen_string_literal: true

require_relative "later_tag"
require_relative "stated_files"
require_relative "tagged"
require_relative "tip_file"
require_relative "version_stand"

module Cutter
  class VersionWrite
    def initialize(preview, tag, stated)
      @preview = preview
      @tag = tag
      @stand = VersionStand.new(tag, stated)
    end

    # @dynamic tag
    attr_reader :tag

    def needed? = @stand.needed?

    def ahead? = @stand.ahead?

    def ahead_said(commit) = @stand.ahead_said(commit)

    def held(commit, github)
      @stand.unwritable(commit[0, 7].to_s) || LaterTag.new(@preview.news, Tagged.new(@tag, commit)).problem(github)
    end

    def reverted?(step, branch_hold)
      hold = branch_hold.of_version(@preview.project, @tag)
      hold&.tell(step) { nil }
      hold ? true : false
    end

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
