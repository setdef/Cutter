# frozen_string_literal: true

require_relative "../lib/cutter/changelog_text"

class DatedSections
  def initialize(text)
    @text = text
    @changelog = Cutter::ChangelogText.new(text)
  end

  def lines = @changelog.lines[@changelog.layout.older].to_a

  def problem = (@changelog.problem unless @text.empty?)
end
