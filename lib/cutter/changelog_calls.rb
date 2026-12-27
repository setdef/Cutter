# frozen_string_literal: true

require_relative "changelog_call"
require_relative "prerelease_call"
require_relative "prerelease_news"

module Cutter
  module ChangelogCalls
    def self.at(news, place)
      # A release line releases patches alone, so only what is new since its
      # newest tag counts there. What a tag without a release listed, one
      # that broke something included, went into that tag's version.
      of(news, place.line? ? news.changes_since_tag : news.changes)
    end

    def self.of(news, changes = news.changes)
      # PrereleaseNews numbers pre-releases, and other news has none to
      # number.
      news.is_a?(PrereleaseNews) ? PrereleaseCall.new(news, changes) : ChangelogCall.new(news, changes)
    end
  end
end
