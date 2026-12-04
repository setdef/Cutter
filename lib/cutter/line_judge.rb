# frozen_string_literal: true

require_relative "judged_lines"
require_relative "tagged_lines"

module Cutter
  class LineJudge
    def initialize(backports, now)
      @backports = backports
      @now = now
    end

    def judge(github, project, released)
      tagged = TaggedLines.new(github, project, released)
      JudgedLines.new(tagged, @backports.living(tagged, @now))
    end
  end
end
