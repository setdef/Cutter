# frozen_string_literal: true

require_relative "listed_texts"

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

    def listed_texts = ListedTexts.new(@news.listed)

    def unreleased_link(label) = "[#{label}]: #{@url}/compare/#{@tag}...HEAD"

    def release_link = "[#{version}]: #{@url}/releases/tag/#{@tag}"
  end
end
