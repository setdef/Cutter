# frozen_string_literal: true

require_relative "changelog"
require_relative "changelog_footer"
require_relative "visible_lines"

module Cutter
  class ChangelogLayout
    def initialize(lines, start)
      @lines = lines
      @first = start + 1
    end

    def head = 0...@first

    def unreleased = @first...stop

    def visible = visible_after.select { it < stop }

    def older = stop...footer

    def footer
      place = @lines.size
      place -= 1 while place > @first && ChangelogFooter.line?(@lines.fetch(place - 1))
      place
    end

    private

    def stop = [visible_after.find { Changelog::SECTION_END.match?(@lines.fetch(it)) }, footer].compact.min.to_i

    def visible_after = VisibleLines.new(@lines.drop(@first)).indices.map { it + @first }
  end
end
