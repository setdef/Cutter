# frozen_string_literal: true

require_relative "changelog_commits"

module Cutter
  class ChangelogEdits < ChangelogCommits
    private

    def edits = super.select(&:documentation?)
  end
end
