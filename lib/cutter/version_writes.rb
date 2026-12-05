# frozen_string_literal: true

require_relative "version_write"

module Cutter
  module VersionWrites
    def self.needed(github, previews, commit) = previews.filter_map { of(github, it, commit) }.select(&:needed?)

    def self.of(github, preview, commit)
      tag = preview.releasable
      tag && VersionWrite.new(preview, tag, preview.project.version_files.at(github, commit, preview.news))
    end
  end
end
