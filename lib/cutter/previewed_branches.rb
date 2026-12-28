# frozen_string_literal: true

require_relative "series"
require_relative "version"

module Cutter
  class PreviewedBranches
    def initialize(settings)
      @packages = settings.packages
      @trunk = settings.branches.trunk
    end

    def include?(branch)
      branch == @trunk || Version::RELEASE_BRANCH.match?(branch) || @packages.of_branch(branch).any?
    end

    def to_s = Series.new([@trunk, "a release/X.Y branch", *@packages.release_branches], "or").to_s
  end
end
