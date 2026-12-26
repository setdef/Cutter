# frozen_string_literal: true

module Cutter
  class ReadOnce
    def initialize
      @answers = {}
    end

    def from(github) = Reads.new(github, @answers)
  end

  class Reads
    def initialize(github, answers)
      @github = github
      @answers = answers
    end

    def file(path, commit) = once([path, commit]) { @github.file(path, commit) }

    def tree(commit) = once([commit]) { @github.tree(commit) }

    def commits(base, head) = once([base, head]) { @github.commits(base, head) }

    private

    def once(question) = @answers.fetch(question) { @answers[question] = yield }
  end
end
