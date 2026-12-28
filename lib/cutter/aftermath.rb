# frozen_string_literal: true

require_relative "copied_sections"
require_relative "next_run"
require_relative "stable_move"

module Cutter
  class Aftermath
    def initialize(env, github, report)
      @github = github
      @report = report
      @sections = CopiedSections.new(env, report)
      @next = NextRun.new(env, github, report)
    end

    def of(released, checkouts)
      released.map(&:stable).each { StableMove.new(it, @github, @report.of_stable(it.name)).run }
      @sections.of(released, checkouts)
    end

    def go_on(commit, branch) = @next.after(commit, branch)
  end
end
