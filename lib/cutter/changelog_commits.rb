# frozen_string_literal: true

require_relative "changelog_edit"
require_relative "mainline"

module Cutter
  class ChangelogCommits
    include Enumerable

    # Each commit costs a request or more, so the walk stops short of
    # spending a run's requests on a release nobody recorded for long.
    LIMIT = 100

    def initialize(github, path, base, tip)
      @github = github
      @path = path
      @mainline = Mainline.new(github, base, tip)
      @edits = nil
    end

    def each(&) = edits.each(&)

    private

    def edits = @edits ||= commits.map { edit(it) }.select(&:touches?)

    def edit(commit) = ChangelogEdit.new(commit, @github.changed_files(commit.sha), @path)

    def commits = @mainline.commits.then { it.size > LIMIT ? [] : it }
  end
end
