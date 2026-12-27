# frozen_string_literal: true

require "test_helper"
require "support/newest_gems_test_case"

class NewestGemsLeftOutTest < NewestGemsTestCase
  FIRST = RELEASE.call("v1.0.0", "invoice-1.0.0.gem").freeze
  FOUND = [["invoice", "1.0.0", ["invoice-1.0.0.gem"]]].freeze

  def test_leaves_out_a_file_of_another_version
    assert_empty newest(SOLE, RELEASE.call("v1.0.0", "invoice-0.9.0.gem"))
  end

  def test_leaves_out_a_tag_that_cutter_releases_no_version_by
    assert_equal FOUND, newest(SOLE, FIRST, RELEASE.call("nightly", "invoice-2.0.0.gem"))
  end

  def test_leaves_out_a_pre_release_and_a_draft
    later = %w[draft prerelease].map { RELEASE.call("v1.1.0", "invoice-1.1.0.gem").merge(it => true) }

    assert_equal FOUND, newest(SOLE, FIRST, *later)
  end
end
