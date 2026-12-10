# frozen_string_literal: true

require_relative "artifact"
require_relative "checksums"
require_relative "page"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release_checks"
require_relative "tagged"
require_relative "unfinished"

module Cutter
  class Release
    def initialize(tagged:, title:, news:, publication:, marks_prereleases:)
      @tagged = tagged
      @title = title
      @news = news
      @publication = publication
      @marks_prereleases = marks_prereleases
    end

    def problem(github, own_job_id) = ReleaseChecks.new(@tagged, @news, @publication).problem(github, own_job_id)

    # @dynamic tagged, publication
    attr_reader :tagged, :publication

    def published? = @publication.published?

    def announce(step)
      step.publish(@tagged)
      @news.doubt.counted.each { step.note("#{it}.", it) }
    end

    def go_on(step) = Unfinished.new(@tagged, @publication.unfinished).go_on(step)

    def publish(github, err)
      tag = @tagged.tag
      discard_drafts(github, err)
      page = Page.new("#{@title} #{tag.version}", @news.changes.notes)
      github.publish_release(tag: tag.to_s, page:, assets: @publication.assets, prerelease: prerelease?) do |stored|
        Checksums.new(stored).file
      end
    end

    private

    def prerelease? = @marks_prereleases && @tagged.tag.version.prerelease?

    def discard_drafts(github, err)
      tag = @tagged.tag
      github.discard_drafts(tag.to_s).each do |id|
        err.puts("Cutter: deleted the draft release #{id} of #{tag}, which an earlier run left")
      end
    end
  end
end
