# frozen_string_literal: true

module Cutter
  class CommitTag
    def initialize(tagged, news, maker)
      @tagged = tagged
      @news = news
      @maker = maker
    end

    # @dynamic tagged, news
    attr_reader :tagged, :news

    def make
      # A release whose tag is out is finished, whatever landed since, so
      # that no tag is left without its release.
      @maker.make unless made?
    end

    private

    def made? = @news.history.on_commit.any? { it.tag.to_s == @tagged.tag.to_s }
  end
end
