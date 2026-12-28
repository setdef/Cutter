# frozen_string_literal: true

module Cutter
  class Preview
    def initialize(news, project, commit)
      @news = news
      @project = project
      @commit = commit
    end

    # @dynamic news, project
    attr_reader :news, :project

    def idle
      problem = @news.problem
      return "#{short} can't release as #{tag}: #{barred}." unless problem

      @news.unreadable ? undecided(problem) : "Nothing to release: #{problem}."
    end

    def tagged = @tagged ||= @commit.release(@news, @project)

    def stated(github) = @project.files_at(github, @news, tag)

    def releasable = (tagged unless @news.problem || barred)

    private

    def barred = (@barred ||= [@commit.problem(tag, @news)]).first

    def undecided(problem) = "Cutter can't tell what #{short} would release as: #{problem}"

    def short = @commit.sha[0, 7].to_s

    def tag = tagged.tag
  end
end
