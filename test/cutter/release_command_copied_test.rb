# frozen_string_literal: true

require "test_helper"
require "support/line_release_test_case"

class ReleaseCommandCopiedTest < LineReleaseTestCase
  def test_copies_no_section_that_trunk_has_already
    copy(FakeCheckout.new({ "CHANGELOG.md" => LINE }))

    assert_equal [[], []], [scene.trunk.pushed, tracker.changes]
  end

  def test_copies_no_section_without_a_date
    # A person wrote the heading, so what trunk needs of it is theirs too.
    copy(FakeCheckout.new({ "CHANGELOG.md" => InvoiceChangelog::TAGGED }), LINE.sub(" - 2026-11-20", ""))

    assert_equal [["v1.0.1"], []], [github.published.map(&:tag), scene.trunk.pushed]
  end
end
