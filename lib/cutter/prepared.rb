# frozen_string_literal: true

require_relative "prepared_note"
require_relative "release_concerns"
require_relative "run_commit"
require_relative "series"

module Cutter
  class Prepared
    def self.again(commit, story)
      # What the run that `story` tells of made in an earlier try.
      packages = story.env.settings.packages
      new(commit.sha, commit.released_tags.to_a.map { |name| packages.of_tag(name).tag(name) }, story.branch)
    end

    def initialize(commit, tags, branch)
      @commit = commit
      @tags = tags
      @branch = branch
    end

    def tell(step)
      # The other jobs check it out as they do any run's commit.
      RunCommit.new(@commit, @tags).tell(step)
      step.summarize("#{@commit[0, 7]} is the commit that this run releases as #{Series.new(names)}.")
    end

    def note = PreparedNote.new({ commit: @commit, tags: names })

    def keep(path) = note.write(path)

    def settle(desk) = desk.settle([], [ReleaseConcerns.branch_key(@branch)], 0)

    private

    def names = @tags.map(&:to_s)
  end
end
