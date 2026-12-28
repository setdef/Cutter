# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitPathsTest < VersionCommitTestCase
  # acme/invoice keeps its gem's version file and the examples of its pages.
  WITH_DOCS = <<~YAML
    version-files:
      - {path: lib/invoice/version.rb, kind: version.rb}
      - {paths: docs/*.md, before: 'tag: "v', after: '"'}
  YAML
  PAGE = %(tag: "v0.3.2"\ntag: "v0.1.0"\ntag: "v0.3.2"\n)

  def test_writes_the_version_into_every_place_an_entry_covers
    hold_and_tip("docs/a.md" => PAGE)
    run_untagged

    assert_equal([PAGE.gsub("0.3.2", "0.4.0")], checkout.pushed.map { it.files["docs/a.md"] })
  end

  def test_writes_nothing_and_says_so_when_an_entry_covers_no_place
    hold_and_tip("docs/a.md" => "No example.\n")
    run_untagged

    assert_includes annotations, "version-files[1], whose paths are docs/*.md, covers no place that states " \
                                 "0.3.2, so Cutter can't write 0.4.0 into them"
    assert_empty checkout.pushed
  end

  private

  def hold_and_tip(pages)
    stated = pages.merge(GEM => version("0.3.2"))
    held(files: HELD.fetch(:files).merge([".config/cutter.yml", SHA] => WITH_DOCS)
                    .merge(stated.transform_keys { [it, SHA] }))
    tip(stated)
  end
end
