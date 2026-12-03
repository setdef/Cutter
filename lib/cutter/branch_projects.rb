# frozen_string_literal: true

module Cutter
  class BranchProjects
    def initialize(packages, branch)
      @packages = packages
      @branch = branch
    end

    def to_a = @packages.of_branch(@branch).then { it.empty? ? @packages.to_a : it }
  end
end
