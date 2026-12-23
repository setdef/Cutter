# frozen_string_literal: true

require_relative "hold"

module Cutter
  class CommitTag
    def initialize(github, tagged, news, workflows)
      @github = github
      @workflows = workflows
      @tagged = tagged
      @news = news
    end

    # @dynamic tagged, news
    attr_reader :tagged, :news

    def problem
      return if made? || !@workflows.differs?

      app = @github.app_problem
      return Hold.warning(app) if app

      @workflows.hold unless @github.app?
    end

    def make
      return if made?

      # GitHub refuses the run's token a tag at a commit whose workflow files
      # differ from the default branch's, and only then is the App's token
      # needed. A tag made with the App's token starts the caller's workflows
      # that run on a push of a tag, which one made with the run's token
      # would not, since GitHub starts no run for an event that GITHUB_TOKEN
      # causes; the run for the tag then follows the release.
      @workflows.differs? ? @github.create_tag_with_app(name, commit) : @github.create_tag(name, commit)
    end

    private

    def name = @tagged.tag.to_s

    def commit = @tagged.commit

    def made? = @news.history.on_commit.any? { it.tag.to_s == name }
  end
end
