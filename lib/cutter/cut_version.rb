# frozen_string_literal: true

require_relative "built_version"
require_relative "cut_match"

module Cutter
  class CutVersion < BuiltVersion
    private

    def match(found) = CutMatch.new(found, facts, "the cut workflow")

    def lacking(tag)
      "the cut workflow cut no #{tag} in this run, as the summary of its job says, so Cutter releases nothing: a " \
        "later commit's run releases #{short}'s changes"
    end
  end
end
