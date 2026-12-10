# frozen_string_literal: true

module Cutter
  class CalledVersion
    def initialize(tag, news)
      @tag = tag
      @news = news
    end

    def problem = @news.call.refusal(@tag)
  end
end
