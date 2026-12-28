# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandFilesTest < PrepareTestCase
  SETTINGS = ".config/cutter.yml"

  def test_leaves_a_version_alone_that_a_person_raised_past_the_changelogs
    held({ "lib/version.rb" => "VERSION = \"0.5.0\"\n" })

    assert_equal 0, prepare
    assert_left_alone("it never lowers a version")
    assert_empty tracker.changes
  end

  def test_files_an_issue_for_a_version_that_it_cant_read
    held({ SETTINGS => "version-files: [{path: VERSION, before: \"\", after: \"\"}]\n", "VERSION" => "0.03.2\n" })

    assert_equal 0, prepare
    assert_left_alone("can't tell whether 0.03.2 is higher than 0.4.0")
    assert_equal ["Cutter can't finish the release of `v0.4.0`"], tracker.changes.map(&:title)
  end

  def test_files_an_issue_when_a_listed_file_is_gone
    held({ ".config/cutter.yml" => "version-files: [{path: VERSION, before: \"\", after: \"\"}]\n" })
    prepare

    assert_left_alone("VERSION")
    assert_equal 1, tracker.changes.size
  end
end
