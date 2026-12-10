# frozen_string_literal: true

require_relative "changelog_call"

module Cutter
  class CalledVersion
    def initialize(tag, news)
      @tag = tag
      @news = news
    end

    def problem = ChangelogCall.new(@news).refusal(@tag)
  end
end
