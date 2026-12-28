# frozen_string_literal: true

require_relative "checksums"
require_relative "page"
require_relative "project_tags"

module Cutter
  class Publication
    def initialize(github, news, artifact)
      @github = github
      @news = news
      @tag = news.tagged.tag
      @artifact = artifact
    end

    def put(repository, log)
      discard_drafts(log)
      @github.publish_release(tag: @tag.to_s, page: page(repository), assets: @artifact.assets) do |stored|
        Checksums.new(stored).file
      end
    end

    private

    def discard_drafts(log)
      @github.discard_drafts(@tag.to_s).each do |id|
        log.puts("Cutter: deleted the draft release #{id} of #{@tag}, which an earlier run left")
      end
    end

    def page(repository)
      project = @news.project
      latest = @tag.latest?(ProjectTags.new(@github, project))
      Page.new("#{project.name || repository} #{@tag.version}", @news.changes.notes, @tag, latest)
    end
  end
end
