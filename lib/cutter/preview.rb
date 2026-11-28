# frozen_string_literal: true

require_relative "entry_count"
require_relative "tag"

module Cutter
  class Preview
    def initialize(news, commit, path)
      @news = news
      @commit = commit
      @path = path
    end

    def report(step)
      problem = @news.problem
      return step.preview(release_line, commit: @commit, version:, tag:) unless problem

      hold(step, problem)
    end

    private

    def hold(step, problem)
      return step.preview("Nothing to release: #{problem}.") unless @news.unreadable

      step.preview(undecided(problem), problem:)
    end

    def undecided(problem) = "Cutter can't tell what #{short} would release as: #{problem}"

    def release_line = "#{short} would release as #{tag}: #{@path} lists #{EntryCount.new(@news.changes)}."

    def short = @commit[0, 7].to_s

    def version = @news.changes.version_after(@news.previous_version)

    def tag = Tag.new("v#{version}")
  end
end
