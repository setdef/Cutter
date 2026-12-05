# frozen_string_literal: true

require_relative "stated_files"
require_relative "version_write"

module Cutter
  module VersionWrites
    def self.needed(github, previews, commit) = previews.filter_map { of(github, it, commit) }.select(&:needed?)

    def self.of(github, preview, commit)
      tag = preview.releasable
      tag && VersionWrite.new(preview, tag, StatedFiles.new(github, preview.project.version_files, commit))
    end
  end
end
