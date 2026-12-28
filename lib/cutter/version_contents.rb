# frozen_string_literal: true

require_relative "series"

module Cutter
  class VersionContents
    def initialize(github, commit, plans)
      @github = github
      @commit = commit
      @plans = plans
    end

    # @dynamic commit
    attr_reader :commit

    def tagged? = @github.tags.keys.intersect?(tags)

    def include?(sha) = sha == @commit || (@github.contains?(@commit, sha) && @plans.any? { it.adds?(sha) })

    def shown(sha)
      short = sha[0, 7]
      sha == @commit ? "Cutter's commit #{short}" : "#{short}, which is in #{Series.new(tags)}"
    end

    private

    def tags = @plans.map { it.tag.to_s }
  end
end
