# frozen_string_literal: true

require_relative "version"

module Cutter
  class ChangelogCall
    def initialize(news)
      @news = news
    end

    def version = @news.changes.version_after(previous)

    def unread = nil

    def held(_tag) = nil

    def refusal(tag) = (tag.uncalled(@news, version) unless allowed.include?(tag.version))

    private

    def previous = @news.previous&.version

    def allowed
      # Cutter never picks 1.0.0, so it takes the tag of a person who does,
      # after a 0.X.Y release.
      previous&.stable? == false ? [version, Version::STABLE] : [version]
    end
  end
end
