# frozen_string_literal: true

require_relative "past_owners"
require_relative "version"
require_relative "version_write"
require_relative "written_files"

module Cutter
  module VersionWrites
    def self.needed(github, previews, checkout) = previews.filter_map { of(github, it, checkout) }.select(&:needed?)

    def self.of(github, preview, checkout)
      tag = preview.releasable or return
      news = preview.news
      target = Version.parse(tag.version.to_s)
      files = WrittenFiles.new(github, preview.project, news, target)
      VersionWrite.new(preview, tag, files.stated(PastOwners.new(checkout, news, target)))
    end
  end
end
