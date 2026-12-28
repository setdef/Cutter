# frozen_string_literal: true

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
  end
end
