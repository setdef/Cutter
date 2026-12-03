# frozen_string_literal: true

require_relative "line_concerns"
require_relative "line_outcome"

module Cutter
  class UnpushedLine
    # What a push says that didn't land for a cause a later run may not meet
    # again, by the answer that tells it.
    LATER = { raced: "%<line>s moved while Cutter carried fixes onto it; a later run carries them",
              failed: "git push failed; a later run carries the fixes onto %<line>s" }.freeze

    def initialize(line, said, problem)
      @line = line
      @said = said
      @problem = problem
    end

    def outcome = @problem.is_a?(Symbol) ? later : refused

    private

    def later = LineWarning.new(@line, "#{@said}#{format(LATER.fetch(@problem), line: @line)}")

    def refused
      # A push that GitHub refuses is refused in every run: a later run would
      # carry the same fixes and be refused again.
      summary = "#{@said}#{@problem}, so Cutter carried no fix onto #{@line}."
      LineWarning.new(@line, summary, LineConcerns.refused(@line, summary))
    end
  end
end
