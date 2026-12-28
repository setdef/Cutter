# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandNextTest < PrepareTestCase
  # The commit of v0.4.0 dated its section, as each that prepare makes does.
  OUT = "3e1d2c4".ljust(40, "0").freeze
  LATE = "- `invoice void` no longer fails on an invoice with no lines.\n"

  def test_releases_what_came_after_a_release_and_nothing_that_was_in_it
    after(InvoiceChangelog::RECORDED.sub("## [Unreleased]\n", "## [Unreleased]\n\n### Fixed\n\n- Another crash.\n"))
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
    assert_match(/\A## \[Unreleased\]\n\n## \[0\.4\.1\][^\n]*\n\n### Fixed\n\n- Another crash\.\n\n## \[0\.4\.0\]/,
                 made.files.fetch("CHANGELOG.md"))
  end

  def test_releases_nothing_when_nothing_came_after_a_release
    after(InvoiceChangelog::RECORDED)
    prepare

    assert_left_alone("lists nothing new since v0.4.0")
    assert_empty tracker.changes
  end

  def test_releases_a_change_whose_entry_landed_under_the_heading_of_a_release
    after(InvoiceChangelog::RECORDED.sub(LATE, "#{LATE}- `invoice send` retries.\n"),
          ["lib/invoice.rb", "CHANGELOG.md"])
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
  end

  def test_files_an_issue_for_an_entry_there_that_no_change_of_code_came_with
    after(InvoiceChangelog::RECORDED.sub(LATE, "#{LATE}- `invoice send` retries.\n"), ["CHANGELOG.md"])
    prepare

    assert_left_alone("lists nothing new since v0.4.0")
    assert_equal ["An entry is under ## [0.4.0] in `CHANGELOG.md`, and that release doesn't have it"],
                 tracker.changes.map(&:title)
  end

  def test_releases_nothing_for_a_released_entry_that_a_commit_of_documentation_reworded
    after(InvoiceChangelog::RECORDED.sub(LATE, "- `invoice void` works on an invoice with no lines.\n"),
          ["CHANGELOG.md"])
    prepare

    assert_left_alone("lists nothing new since v0.4.0")
    assert_empty tracker.changes
  end

  def test_releases_the_revert_of_a_change_that_is_out_already
    entry = "## [Unreleased]\n\n### Fixed\n\n- `invoice total` keeps every digit again.\n"
    after(InvoiceChangelog::RECORDED.sub("## [Unreleased]\n", entry),
          messages: { TIP => "revert: x\n\nThis reverts commit #{RELEASED}." })
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
  end

  def test_takes_a_revert_of_a_released_commit_for_no_version_taken_back
    after(InvoiceChangelog::RECORDED, messages: { TIP => "revert: x\n\nThis reverts commit #{OUT}." })
    prepare

    refute_includes summary, "Cutter took v0.4.0 back"
  end

  private

  def after(changelog, changed = ["lib/invoice.rb"], messages: {})
    texts = { ["CHANGELOG.md", OUT] => InvoiceChangelog::RECORDED, ["lib/version.rb", OUT] => "VERSION = \"0.4.0\"\n",
              ["CHANGELOG.md", TIP] => changelog, ["lib/version.rb", TIP] => "VERSION = \"0.4.0\"\n",
              ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED }
    scene.checkout = FakeCheckout.new({ "CHANGELOG.md" => changelog, "lib/version.rb" => "VERSION = \"0.4.0\"\n" })
    scene.github = FakeGitHub.new(trunk: [RELEASED, OUT, TIP], tags: { "v0.3.2" => RELEASED, "v0.4.0" => OUT },
                                  releases: %w[v0.3.2 v0.4.0], files: texts,
                                  changed: { TIP => changed, OUT => ["CHANGELOG.md"] },
                                  messages: { OUT => "chore: release v0.4.0", **messages })
  end
end
