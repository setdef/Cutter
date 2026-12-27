# frozen_string_literal: true

module Cutter
  class CommitTag
    def initialize(tagged, preview, maker)
      @tagged = tagged
      @preview = preview
      @maker = maker
    end

    # @dynamic tagged, preview
    attr_reader :tagged, :preview

    def news = @preview.news

    def make
      # A release whose tag is out is finished, whatever landed since, so
      # that no tag is left without its release.
      @maker.make unless made?
    end

    private

    def made? = news.history.on_commit.any? { it.tag.to_s == @tagged.tag.to_s }
  end
end
