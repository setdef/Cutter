# frozen_string_literal: true

require_relative "changelog_text"
require_relative "unreleased_groups"

module Cutter
  class CarriedChangelog
    def initialize(text, changes)
      @changelog = ChangelogText.new(text)
      @changes = changes
    end

    def problem = @changelog.problem

    def to_s = @changelog.rewritten(UnreleasedGroups.of(@changelog).with(@changes).to_a, @changelog.footer)
  end
end
