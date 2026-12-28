# frozen_string_literal: true

module Cutter
  class TipTree
    def initialize(github, checkout)
      @github = github
      @checkout = checkout
      @tip = checkout.tip
    end

    def tree(commit) = commit == @tip ? @checkout.paths : @github.tree(commit)

    def file(path, commit) = commit == @tip ? text(path) : @github.file(path, commit)

    private

    def text(path) = @checkout.read(path)&.scrub
  end
end
