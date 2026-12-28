# frozen_string_literal: true

require_relative "annotated_tag"
require_relative "hold"
require_relative "moved_tag"
require_relative "project_news"
require_relative "release_branch"
require_relative "release_concerns"
require_relative "tagged_files"
require_relative "version"

module Cutter
  class TagStory
    def initialize(env, github)
      @env = env
      @github = github
    end

    def names = [@env.fetch("GITHUB_REF_NAME")]

    def commit = @env.fetch("GITHUB_SHA")

    def idle
      name = names.first.to_s
      return if @env.settings.packages.of_tag(name).tag(name).version == Version::STABLE

      "Cutter doesn't release #{name}, since the only tag that a person pushes for it is 1.0.0's."
    end

    def hold(plans)
      plans.reject(&:published?).filter_map { refused(it.news) }.first
    end

    def goes_on?
      # The branch goes on by itself.
      false
    end

    private

    def refused(news)
      tag = news.tagged.tag
      problem = checks(news, tag).lazy.filter_map(&:problem).first or return
      message = "#{problem}, so Cutter doesn't release it. Its tag stays, so delete it before you push it again"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.release(tag, message)])
    end

    def checks(news, tag)
      [AnnotatedTag.new(@github, tag), MovedTag.new(@github, tag, commit), ReleaseBranch.new(@github, tag, commit),
       news, files(news.project, tag)]
    end

    def files(project, tag)
      TaggedFiles.new(project.files_at(@github, ProjectNews.new(@github, project).at(commit), tag), tag)
    end
  end
end
