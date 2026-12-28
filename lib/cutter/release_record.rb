# frozen_string_literal: true

require_relative "entries_since"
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

    def with_missing(_changelog) = [self]

    def match(unreleased, commit)
      moves_unreleased? ? @news.matched(unreleased, commit) : EntriesSince.nothing(unreleased)
    end

    def moves_unreleased? = true

    def unreleased_link(label) = "[#{label}]: #{@url}/compare/#{@tag}...HEAD"

    def release_link = "[#{version}]: #{@url}/releases/tag/#{@tag}"

    def command(caller) = RecordCommand.of(caller, @tag.version, @news.previous&.version)

    def on_line(earlier) = LineRecord.new(earlier, tag: @tag, date: @date, news: @news, repository_url: @url)

    def copy = CopiedRecord.new(tag: @tag, date: @date, news: @news, repository_url: @url)
  end

  class LineRecord < ReleaseRecord
    def initialize(earlier, tag:, date:, news:, repository_url:)
      super(tag:, date:, news:, repository_url:)
      @earlier = earlier
    end

    def with_missing(changelog)
      # A line is cut at a release's tagged commit, before the commit that
      # records it on trunk, so the line's changelog still lists that
      # release's entries under `## [Unreleased]`, and this record takes them
      # out of there with its own.
      [self, *@earlier.missing_from(changelog)]
    end
  end

  class CopiedRecord < ReleaseRecord
    def moves_unreleased?
      # Trunk hasn't released what a release branch released, so its entries
      # stay under `## [Unreleased]` for the next release from trunk to list.
      # The link still compares from trunk's own last release, since a
      # release branch's tag is in no history of trunk's.
      false
    end
  end
end
