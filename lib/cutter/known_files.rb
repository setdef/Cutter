# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class KnownFiles < StatedFiles
    def initialize(commit, written, &)
      super(commit, &)
      @written = written
    end

    def ahead_of(version)
      # The change that called for a version Cutter wrote may be gone since,
      # as after a revert, and nobody chose that version.
      super.reject { @written.wrote?(it) }
    end
  end
end
