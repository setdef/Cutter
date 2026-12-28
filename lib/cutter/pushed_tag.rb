# frozen_string_literal: true

require_relative "annotated_tag"
require_relative "moved_tag"
require_relative "project_news"
require_relative "release_branch"
require_relative "tagged_files"

module Cutter
  class PushedTag
    def initialize(github, news)
      @github = github
      # What the commit of a tag that a person pushed says of its release.
      @news = news
      tagged = news.tagged
      @tag = tagged.tag
      @commit = tagged.commit
    end

    def problem = checks.lazy.filter_map(&:problem).first

    private

    def checks
      [AnnotatedTag.new(@github, @tag), MovedTag.new(@github, @tag, @commit),
       ReleaseBranch.new(@github, @tag, @commit), @news, files]
    end

    def files
      project = @news.project
      TaggedFiles.new(project.files_at(@github, ProjectNews.new(@github, project).at(@commit), @tag), @tag)
    end
  end
end
