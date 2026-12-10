# frozen_string_literal: true

require "test_helper"
require "support/proven_test_case"

class ProvenVersionTest < ProvenTestCase
  LIMIT = "a commit that writes versions changes only the version files' lines that state them, from lower ones"
  # Two packages, each with a version file under its changelog's folder,
  # which Cutter finds.
  PACKAGES = "packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n  " \
             "- {prefix: receipt/, changelog: receipt/CHANGELOG.md}\n"

  def self.entry(text, mode = "100644") = Cutter::TreeEntry.new(mode, "blob", CannedFiles.blob(text))

  def test_proves_a_version_commit_that_writes_the_files_cutter_finds
    hold_found

    assert_proven("it writes v0.4.0 into the version files and changes nothing else", "version")
  end

  def test_proves_a_version_commit_that_writes_each_packages_files
    packages

    assert_proven("it writes invoice/v0.4.0, receipt/v1.3.0 into the version files and changes nothing else", "version")
  end

  def test_doubts_a_version_commit_that_lowers_a_version
    written("0.5.0", "0.4.0")

    assert_doubted("it changes #{GEM}, where #{LIMIT}")
  end

  def test_doubts_a_version_commit_over_a_version_it_cant_read
    written("0.4.0.pre", "0.4.0")

    assert_doubted("it changes #{GEM}, where #{LIMIT}")
  end

  def test_doubts_a_version_commit_that_changes_more_of_a_version_file_than_its_line
    written("0.3.2", "0.4.0", added: { GEM => "#{ruby('0.4.0')}# more\n" })

    assert_doubted("it changes #{GEM}, where #{LIMIT}")
  end

  def test_doubts_a_version_commit_that_changes_a_file_it_doesnt_declare
    written("0.3.2", "0.3.2", added: { "VERSION" => "0.4.0\n" })

    assert_doubted("it changes VERSION, where #{LIMIT}")
  end

  def test_doubts_a_version_commit_that_changes_a_version_files_mode
    written("0.3.2", "0.4.0", entries: { SHA => { settings_file => ProvenVersionTest.entry(declared),
                                                  GEM => ProvenVersionTest.entry(ruby("0.4.0"), "100755") } })

    assert_doubted("it changes #{GEM}, where #{LIMIT}")
  end

  def test_doubts_a_version_commit_of_a_tag_of_no_package
    written("0.3.2", "0.4.0", settings: "packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n")

    assert_doubted("v0.4.0 starts with no package's tag prefix: invoice/")
  end

  private

  def hold_found
    settings = { settings_file => "title: Invoice\n" }
    released = { GEM => ruby("0.3.2") }
    hold(Cutter::CutterCommit.version(["v0.4.0"]).to_s,
         { TAGGED => released, PARENT => { **settings, **released },
           SHA => { **settings, GEM => ruby("0.4.0") } })
  end

  def packages
    before = { "invoice/#{GEM}" => ruby("0.3.2"), "receipt/#{GEM}" => ruby("1.2.0") }
    settings = { settings_file => PACKAGES }
    hold("chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files",
         { TAGGED => before, PARENT => { **settings, **before },
           SHA => { **settings, "invoice/#{GEM}" => ruby("0.4.0"), "receipt/#{GEM}" => ruby("1.3.0") } },
         tags: { "invoice/v0.3.2" => TAGGED, "receipt/v1.2.0" => TAGGED })
  end
end
