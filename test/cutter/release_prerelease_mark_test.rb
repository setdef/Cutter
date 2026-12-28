# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleasePrereleaseMarkTest < ReleaseTestCase
  BETA = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)

  def test_marks_the_release_of_a_prerelease_version_as_a_prerelease
    publish("v2.0.0-beta.1", BETA)

    assert_equal [true], github.published.map(&:prerelease?)
  end

  def test_marks_the_release_of_any_other_version_as_a_full_release
    publish("v0.4.0")

    assert_equal [false], github.published.map(&:prerelease?)
  end

  def test_marks_the_highest_release_as_the_latest
    publish("v0.4.0")

    assert_equal [true], github.published.map(&:latest?)
  end

  def test_leaves_the_latest_release_to_a_higher_version
    held = InvoiceRepository::HELD
    github_with(tags: held.fetch(:tags).merge("v0.5.0" => "5b0c1d2#{'0' * 33}"), releases: %w[v0.3.2 v0.5.0])
    publish("v0.4.0")

    assert_equal [false], github.published.map(&:latest?)
  end
end
