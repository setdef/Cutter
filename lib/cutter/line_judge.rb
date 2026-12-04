# frozen_string_literal: true

require_relative "tagged_lines"

module Cutter
  class LineJudge
    def initialize(backports, now)
      @backports = backports
      @now = now
    end

    def living(github, project, released) = @backports.living(TaggedLines.new(github, project, released), @now)
  end
end
