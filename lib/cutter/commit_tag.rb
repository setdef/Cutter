# frozen_string_literal: true

require_relative "hold"

module Cutter
  class CommitTag
    def initialize(github, tagged, news)
      @github = github
      @tagged = tagged
      @news = news
      @differs = nil
    end

    # @dynamic tagged, news
    attr_reader :tagged, :news

    def problem
      return if made? || !differs?

      app = @github.app_problem
      return Hold.warning(app) if app

      Hold.notice(refused) unless @github.app?
    end

    def make
      return if made?

      # GitHub refuses the run's token a tag at a commit whose workflow files
      # differ from the default branch's, and only then is the App's token
      # needed.
      differs? ? @github.create_tag_with_app(name, commit) : @github.create_tag(name, commit)
    end

    private

    def name = @tagged.tag.to_s

    def commit = @tagged.commit

    def made? = @news.on_commit.any? { it.tag.to_s == name }

    def differs? = (@differs ||= [@github.workflows_differ?(commit)]).first

    def refused
      short = commit[0, 7]
      "the workflow files at #{short} differ from those on the default branch, and GitHub refuses the run's " \
        "token a tag at such a commit, so Cutter releases nothing from #{short}: a later commit's run releases " \
        "its changes, or give the release workflow a GitHub App with the app-id input and the app-private-key secret"
    end
  end
end
