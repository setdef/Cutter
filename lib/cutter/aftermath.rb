# frozen_string_literal: true

require_relative "copied_sections"
require_relative "next_run"
require_relative "stable_moves"

module Cutter
  class Aftermath
    def initialize(env, github, report)
      @stable = StableMoves.new(env, github, report)
      @sections = CopiedSections.new(env, report)
      @next = NextRun.new(env, github, report)
    end

    def of(released, checkouts, tag_source)
      @stable.after(released, tag_source)
      @sections.of(released, checkouts)
    end

    def go_on(commit, branch) = @next.after(commit, branch)
  end
end
