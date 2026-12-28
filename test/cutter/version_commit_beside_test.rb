# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitBesideTest < VersionCommitTestCase
  # Cutter released v0.4.0 from WRITTEN, a version commit on PASSED that no
  # branch holds. The run's commit came after PASSED, so its files still state
  # 0.3.2.
  PASSED = "5b0c1d2#{'0' * 33}".freeze
  WRITTEN = "9c8b7a6#{'0' * 33}".freeze
  EXPORT = "### Added\n\n- `invoice export` writes a CSV file.\n\n"
  LISTED = InvoiceChangelog::RELEASED.sub("### Fixed", "#{EXPORT}### Fixed")
  PAGES = <<~YAML
    version-files:
      - {paths: docs/*.md, before: 'tag: "v', after: '"'}
  YAML

  def test_writes_the_next_version_into_places_that_only_an_entry_covers
    after_the_release(PAGES, "docs/a.md" => %(tag: "v0.3.2"\n))
    run_untagged

    assert_equal([[%(tag: "v0.5.0"\n)]], checkout.pushed.map { it.files.values })
  end

  def test_writes_the_next_version_into_the_files_it_finds
    after_the_release("title: Invoice\n", GEM => version("0.3.2"))
    run_untagged

    assert_equal([[version("0.5.0")]], checkout.pushed.map { it.files.values })
  end

  private

  def after_the_release(settings, stated)
    files = { ["CHANGELOG.md", WRITTEN] => LISTED, [".config/cutter.yml", SHA] => settings,
              **stated.transform_keys { [it, SHA] } }
    held(trunk: [InvoiceRepository::RELEASED, PASSED, SHA], beside: { WRITTEN => PASSED }, releases: %w[v0.3.2 v0.4.0],
         tags: { "v0.3.2" => InvoiceRepository::RELEASED, "v0.4.0" => WRITTEN },
         files: HELD.fetch(:files).merge(files))
    tip(stated)
  end
end
