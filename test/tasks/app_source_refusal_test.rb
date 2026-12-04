# frozen_string_literal: true

require "test_helper"
require "support/app_source_test_case"
require "support/artifact_folder"

class AppSourceRefusalTest < AppSourceTestCase
  # A working copy whose code sets the commit but no version to stamp.
  UNSTAMPABLE = { AppSource::DISPATCH => "      COMMIT = nil\n", "exe/cutter" => "", "LICENSES/MIT.txt" => "" }.freeze

  def test_leaves_the_working_copys_code_unstamped
    write("0.9.0")

    assert_includes File.binread(File.join(ROOT, AppSource::DISPATCH)), "COMMIT = nil\n"
  end

  def test_refuses_a_version_that_isnt_a_releases
    assert_raises(ArgumentError) { AppSource.new(ROOT, "0.9", COMMIT) }
  end

  def test_refuses_a_commit_that_isnt_a_full_sha
    assert_raises(ArgumentError) { AppSource.new(ROOT, "0.9.0", COMMIT[0, 7]) }
  end

  def test_stops_on_code_whose_version_it_cant_find
    error = ArtifactFolder.open(UNSTAMPABLE) { |root| assert_raises(RuntimeError) { write("0.9.0", root) } }

    assert_equal "#{AppSource::DISPATCH} has no line VERSION = \"unreleased\" to stamp", error.message
  end
end
