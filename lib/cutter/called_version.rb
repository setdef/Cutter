# frozen_string_literal: true

require_relative "changelog_calls"

module Cutter
  class CalledVersion
    def initialize(tag, news, branch)
      @tag = tag
      @news = news
      @branch = branch
    end

    def problem = ChangelogCalls.at(@news, @branch).refusal(@tag)
  end
end
