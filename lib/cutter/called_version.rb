# frozen_string_literal: true

require_relative "changelog_calls"

module Cutter
  class CalledVersion
    def initialize(tag, news)
      @tag = tag
      @news = news
    end

    def problem = ChangelogCalls.of(@news).refusal(@tag)
  end
end
