# frozen_string_literal: true

require_relative "hold"
require_relative "tip_file"
require_relative "version"
require_relative "version_stand"

module Cutter
  class NumberedFiles
    def initialize(tag, stated)
      @version = tag.version
      @stand = VersionStand.new(tag, stated)
    end

    def write(checkout)
      short = checkout.tip[0, 7].to_s
      @stand.unwritable(short) || ahead(short) || rewrite(checkout)
    end

    private

    def ahead(short)
      # A version that a person raised past the changelog's is theirs, and no
      # run lowers it.
      Hold.notice(@stand.ahead_said(short)) if @stand.ahead?
    end

    def rewrite(checkout)
      TipFiles.new(checkout, @stand.files).write(Version.parse(@version.to_s))
      nil
    end
  end
end
