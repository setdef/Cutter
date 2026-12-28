# frozen_string_literal: true

require_relative "hold"

module Cutter
  class TagMaker
    def initialize(github, tagged, workflows, &held)
      @github = github
      @tagged = tagged
      @workflows = workflows
      @held = held
    end

    def make = @held.call || made

    private

    def made = (make_past_refusal if @workflows.refuse? { @github.create_tag(name, commit) })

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
  end
end
