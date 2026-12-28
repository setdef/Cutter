# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandSaidTest < ReleaseCommandTestCase
  def test_takes_the_notes_from_the_dated_section
    release

    assert_equal InvoiceChangelog::RECORDED.lines.drop(4).join, github.published.fetch(0).page.notes
  end

  def test_publishes_the_files_that_the_run_built
    release

    assert_equal %w[SHA256SUMS invoice-0.4.0.gem], github.published.fetch(0).assets.keys.sort
  end

  def test_tells_later_jobs_what_it_released
    release

    assert_equal ["true", PREPARED, "0.4.0", "v0.4.0",
                  JSON.generate({ "" => { tag: "v0.4.0", version: "0.4.0", commit: PREPARED } })],
                 outputs.values_at("published", "commit", "version", "tag", "releases")
  end

  def test_releases_a_project_that_builds_no_files
    assert_equal 0, release({ "CUTTER_ARTIFACT" => "" })
    assert_equal([["v0.4.0", {}]], github.published.map { [it.tag, it.assets] })
  end
end
