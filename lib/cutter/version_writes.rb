# frozen_string_literal: true

require_relative "version_write"

module Cutter
  module VersionWrites
    def self.needed(github, previews) = previews.filter_map { of(github, it) }.select(&:needed?)

    def self.of(github, preview)
      tagged = preview.releasable
      # A version commit on the run's commit has the version already.
      return if !tagged || tagged.commit != preview.news.commit

      tag = tagged.tag
      VersionWrite.new(preview, tag, preview.project.files_at(github, preview.news, tag))
    end
  end
end
