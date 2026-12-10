# frozen_string_literal: true

require_relative "changelog_call"
require_relative "prerelease_call"
require_relative "prerelease_news"

module Cutter
  module ChangelogCalls
    def self.of(news)
      # PrereleaseNews numbers pre-releases, and other news has none to
      # number.
      news.is_a?(PrereleaseNews) ? PrereleaseCall.new(news) : ChangelogCall.new(news)
    end
  end
end
