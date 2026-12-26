# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitRestoredTest < VersionCommitTestCase
  # Only the examples of its pages state acme/invoice's version.
  PLACES = "version-files: [{paths: docs/*.md, before: 'tag: \"v', after: '\"'}]\n"
  PAGE = "docs/a.md"
  # Cutter wrote 0.5.0 into the page, and a revert put the release before,
  # 0.3.2, back into one place of it.
  TEXT = %(tag: "v0.5.0"\ntag: "v0.3.2"\n)
  WROTE = "c" * 40
  FILES = HELD.fetch(:files).merge([".config/cutter.yml", SHA] => PLACES, [PAGE, SHA] => TEXT).freeze

  def test_moves_the_places_it_wrote_beside_those_a_revert_put_back
    held(trunk: [InvoiceRepository::RELEASED, "b" * 40, WROTE, SHA], files: FILES,
         messages: { WROTE => "chore: write v0.5.0 into the version files" })
    tip({ PAGE => TEXT })
    run_untagged

    assert_equal([%(tag: "v0.4.0"\n) * 2], checkout.pushed.map { it.files[PAGE] })
  end
end
