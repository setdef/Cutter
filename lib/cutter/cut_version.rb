# frozen_string_literal: true

require_relative "built_version"

module Cutter
  class CutVersion < BuiltVersion
    private

    def workflow = "the cut workflow"

    def lacking(tag)
      "the cut workflow cut no #{tag} in this run, so Cutter releases nothing: a later commit's run releases " \
        "#{short}'s changes"
    end
  end
end
