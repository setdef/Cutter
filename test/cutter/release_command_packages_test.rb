# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/release_command_test_case"

class ReleaseCommandPackagesTest < ReleaseCommandTestCase
  SETTINGS = "packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n  " \
             "- {prefix: receipt/, changelog: receipt/CHANGELOG.md}\n"
  TAGS = %w[invoice/v0.4.0 receipt/v0.4.0].freeze
  FILES = { "invoice/invoice.gem" => "a", "receipt/receipt.gem" => "b" }.freeze

  def test_gives_each_package_the_files_under_its_prefix
    assert_equal 0, packages(FILES)
    assert_equal([["invoice/v0.4.0", %w[SHA256SUMS invoice.gem]], ["receipt/v0.4.0", %w[SHA256SUMS receipt.gem]]],
                 github.published.map { [it.tag, it.assets.keys.sort] })
  end

  def test_fails_for_a_file_that_is_no_packages
    assert_equal 1, packages({ **FILES, "notes.txt" => "c" })
    assert_nothing_out("the artifact release holds notes.txt, which is under no package's tag prefix")
  end

  def test_fails_when_the_run_built_no_file_of_a_package
    assert_equal 1, packages(FILES.except("receipt/receipt.gem"))
    assert_nothing_out("the artifact release holds no file under receipt/")
  end

  private

  def packages(built)
    changelogs = %w[invoice receipt].to_h { [["#{it}/CHANGELOG.md", PREPARED], InvoiceChangelog::RECORDED] }
    held(files: { [".config/cutter.yml", RELEASED] => SETTINGS, **changelogs }, tags: {}, releases: [])
    ArtifactFolder.open(built) { release({ "CUTTER_ARTIFACT_PATH" => it }, note: { commit: PREPARED, tags: TAGS }) }
  end
end
