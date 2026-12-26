# frozen_string_literal: true

require_relative "uncovered"

module Cutter
  class ProjectEntries
    # The most files the entries of one settings file match together. Each
    # costs a request, and a version is released by two runs that read them
    # all, or three with the proven-commit workflow, within an hour in which
    # GitHub allows a repository's runs 1,000 requests together.
    MOST = 200

    def initialize(entries = [], all = entries)
      @entries = entries
      @all = all
    end

    def none? = @entries.empty?

    def names = @entries.map(&:name)

    def lines(texts) = @entries.flat_map { it.lines(texts) }

    def stated(texts, kept, claims)
      problem = problem(texts) unless none?
      problem ? names.map { Uncovered.new(it, problem) } : @entries.flat_map { it.stated(texts, kept, claims) }
    end

    private

    def problem(texts)
      return "GitHub lists only part of the commit's files, so Cutter can't match the paths of version-files" unless
        texts.paths

      size = @all.flat_map { it.paths(texts) }.uniq.size
      "the paths of version-files match #{size} files, and Cutter reads at most #{MOST} in one run" if size > MOST
    end
  end
end
