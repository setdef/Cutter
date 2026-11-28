# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleaseTest < ReleaseTestCase
  def setup = publish("v0.4.0")

  def test_publishes_the_tag
    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_titles_the_release_with_the_title_and_version
    assert_equal ["Invoice 0.4.0"], github.published.map(&:title)
  end

  def test_publishes_the_artifacts_files_and_their_checksums
    assert_equal([%w[SHA256SUMS invoice-0.4.0.gem]], github.published.map { it.assets.keys.sort })
  end

  def test_lists_each_file_in_the_checksums
    assert_match(/\A\h{64}  invoice-0\.4\.0\.gem\n\z/, github.published.fetch(0).assets["SHA256SUMS"])
  end

  def test_publishes_the_checksums_after_the_files_they_list
    assert_equal %w[invoice-0.4.0.gem SHA256SUMS], github.published.fetch(0).assets.keys
  end
end
