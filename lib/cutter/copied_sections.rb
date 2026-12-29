# frozen_string_literal: true

require_relative "caller_repository"
require_relative "recording"

module Cutter
  class CopiedSections
    def initialize(env, report)
      @url = CallerRepository.url(env)
      @trunk = env.settings.branches.trunk
      # Trunk has the section of what came from trunk.
      @from_trunk = env.fetch("GITHUB_REF_NAME") == @trunk
      @report = report
    end

    def of(released, checkouts)
      return if @from_trunk

      released.map(&:news).each { copy(it, checkouts.call(@trunk)) unless it.tagged.first_stable? }
    end

    private

    def copy(news, checkout)
      record = news.record(@url) or return
      problem = Recording.new(checkout:, path: news.project.changelog, record:, log: @report.log).problem
      tag = news.tagged.tag
      problem ? @report.left(tag, problem) : @report.said("#{@trunk}'s changelog has the section of #{tag}.")
    end
  end
end
