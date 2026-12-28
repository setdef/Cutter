# frozen_string_literal: true

module Cutter
  class ChangelogCall
    def initialize(news, changes)
      @news = news
      @changes = changes
    end

    def version = called

    private

    def previous = @news.previous&.version

    def called = @changes.version_after(previous)
  end
end
