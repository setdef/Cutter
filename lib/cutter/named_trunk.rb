# frozen_string_literal: true

require_relative "settings_file"

module Cutter
  class NamedTrunk
    def initialize(github, name)
      @github = github
      @name = name
    end

    def missing(outcome)
      return if @github.branch(@name).commit

      "GitHub has no branch #{@name}, which Cutter takes for your mainline branch, so #{outcome}: give that branch's " \
        "name as trunk in #{SettingsFile::PATH}#{example}"
    end

    private

    def example = (", such as trunk: main" unless @name == "main")
  end
end
