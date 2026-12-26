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

    def make
      make_past_refusal if !made? && @workflows.refuse? { @github.create_tag(name, commit) }
    end

    private

    def make_past_refusal
      app = @github.app_problem
      return Hold.warning(app) if app

      @github.app? ? make_with_app : @workflows.hold
    end

    def make_with_app
      # A tag made with the App's token starts the caller's workflows that run
      # on a push of a tag, which one made with the run's token would not,
      # since GitHub starts no run for an event that GITHUB_TOKEN causes; the
      # run for the tag then follows the release.
      @github.create_tag_with_app(name, commit)
      nil
    end

    def name = @tagged.tag.to_s

    def commit = @tagged.commit

    def made? = @news.history.on_commit.any? { it.tag.to_s == name }
  end
end
