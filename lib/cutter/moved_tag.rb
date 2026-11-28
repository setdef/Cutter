# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class MovedTag < TagCheck
    def initialize(github, tag, built)
      super(github, tag)
      @built = built
    end

    def problem
      now = github.tag_commit(tag.to_s)
      return if now == @built

      "#{tag} now points at #{now[0, 7]}, not #{@built[0, 7]}, which this run built; " \
        "push a new tag on the commit you mean to release"
    end
  end
end
