# frozen_string_literal: true

require_relative "changes"
require_relative "listed_texts"
require_relative "record_command"

module Cutter
  class ReleaseRecord
    def initialize(tag:, date:, news:, repository_url:)
      @tag = tag
      @date = date
      @news = news
      @url = repository_url
    end

    def tag = @tag.to_s

    def version = @tag.version.to_s

    def section = ["## [#{version}] - #{@date.utc.strftime('%F')}", "", *@news.changes.notes.lines(chomp: true)]

    def listed_texts(unreleased) = ListedTexts.new(Changes.new([*@news.listed, *against(unreleased).reworded]))

    def doubt(unreleased, changelog) = against(unreleased).doubt(tag, changelog).taken

    def moves_unreleased? = true

    def unreleased_link(label) = "[#{label}]: #{@url}/compare/#{@tag}...HEAD"

    def release_link = "[#{version}]: #{@url}/releases/tag/#{@tag}"

    def command(caller) = RecordCommand.of(caller, @tag.version, @news.previous&.version)

    def copy = CopiedRecord.new(tag: @tag, date: @date, news: @news, repository_url: @url)

    private

    def against(unreleased) = unreleased.against(@news.listed)
  end

  class CopiedRecord < ReleaseRecord
    def listed_texts(_unreleased)
      # Trunk hasn't released what a release branch released, so its entries
      # stay under `## [Unreleased]` for the next release from trunk to list.
      ListedTexts::NONE
    end

    def doubt(_unreleased, _changelog) = []

    def moves_unreleased?
      # The link still compares from trunk's own last release, since a
      # release branch's tag is in no history of trunk's.
      false
    end
  end
end
