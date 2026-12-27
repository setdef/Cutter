# frozen_string_literal: true

require_relative "version"

module Cutter
  class ChangelogCall
    def initialize(news, changes)
      @news = news
      @changes = changes
    end

    def version = called

    def refusal(tag) = (tag.uncalled(@news, version) unless allowed.include?(tag.version))

    private

    def previous = @news.previous&.version

    def called = @changes.version_after(previous)

    def allowed
      # Cutter never picks 1.0.0, so it takes the tag of a person who does,
      # after a 0.X.Y release.
      previous&.stable? == false ? [version, Version::STABLE] : [version]
    end
  end
end
