# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandBetaTest < ReleaseCommandTestCase
  def test_takes_the_notes_of_a_beta_from_what_waits_for_its_final_version
    held(files: { [".config/cutter.yml", RELEASED] => "breaking: pre-release\n",
                  ["CHANGELOG.md", PREPARED] => InvoiceChangelog::TAGGED },
         tags: { "v1.4.0" => RELEASED }, releases: ["v1.4.0"])
    release({}, note: { commit: PREPARED, tags: ["v2.0.0-beta.1"] })
    page = github.published.fetch(0).page

    refute_predicate page, :latest?
    assert_includes page.notes, "- `invoice export` writes a CSV file."
  end
end
