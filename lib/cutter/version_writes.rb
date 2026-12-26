# frozen_string_literal: true

require_relative "version_write"

module Cutter
  module VersionWrites
    def self.needed(github, previews) = previews.filter_map { of(github, it) }.select(&:needed?)

    def self.of(github, preview)
      tag = preview.releasable
      tag && VersionWrite.new(preview, tag, preview.project.files_at(github, preview.news, tag))
    end
  end
end
