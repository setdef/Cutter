# frozen_string_literal: true

require "test_helper"
require "cutter/line_concerns"
require "cutter/release_line"
require "cutter/version"

class LineConcernsTest < Minitest::Test
  # A package's tag prefix may start with an @, which mentions a person in plain text.
  LINE = Cutter::ReleaseLine.new("@acme/invoice/release/1.0", "a" * 40, Cutter::Version.parse("1.0.0"), [])
  SHOWN = "`@acme/invoice/release/1.0`"

  def test_shows_the_line_as_code_in_the_title_of_each_issue
    titles = [Cutter::LineConcerns.red(LINE, "red"), Cutter::LineConcerns.refused(LINE, "refused"),
              Cutter::LineConcerns.app(LINE, "app")].map(&:title)

    assert_equal ["Fixes wait for #{SHOWN}"], titles.uniq
  end

  def test_shows_the_line_as_code_in_what_cutter_tried
    concern = Cutter::LineConcerns.app(LINE, "app")

    assert_includes concern.body("run"), "Cutter tried to bring the fixes that trunk released to #{SHOWN}"
  end
end
