# frozen_string_literal: true

require_relative "cut_build"

module Cutter
  class OwnBuild < CutBuild
    def initialize(env, github, commit, holds)
      super(env, github, commit)
      @holds = holds
    end

    def problem(tagged, preview) = @holds.of(tagged.tag) || super
  end
end
