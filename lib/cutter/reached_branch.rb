# frozen_string_literal: true

module Cutter
  class ReachedBranch
    def initialize(branch)
      @branch = branch
    end

    # @dynamic branch
    attr_reader :branch

    def ref = "refs/heads/#{@branch}"
  end
end
