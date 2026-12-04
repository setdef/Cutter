# frozen_string_literal: true

require_relative "project_tags"
require_relative "tagged_line"

module Cutter
  class TaggedLines
    include Enumerable

    def initialize(github, project, released)
      @github = github
      @project = project
      @released = released
      @lines = nil
    end

    def each(&) = lines.each(&)

    def branch?(branch) = lines.any? { it.branch == branch }

    private

    def lines
      # A line is a minor version from 1.0.0 on below trunk's newest release's
      # minor, with a tag of its own: the project's tags say which lines there
      # are, and the newest tag of each is where its branch begins.
      @lines ||= ProjectTags.new(@github, @project).below(@released.line)
                            .map { TaggedLine.new(it, @project, @github) }
                            .select(&:stable?).uniq(&:branch)
    end
  end
end
