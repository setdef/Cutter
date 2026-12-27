# frozen_string_literal: true

require_relative "version_record"

module Cutter
  class OwnHolds
    def initialize(env, branch_hold, paths)
      @built = VersionRecord.from(env).built
      @branch_hold = branch_hold
      @paths = paths
      @found = {}
    end

    def free(candidates) = candidates.reject { look(it, it.tag) }

    def of(tag) = @found[tag.to_s]

    private

    def look(candidate, tag)
      @found[tag.to_s] = @built.problem(tag) || candidate.held(@branch_hold, @paths)
    end
  end
end
