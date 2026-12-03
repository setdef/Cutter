# frozen_string_literal: true

require "test_helper"
require "support/pin_text"
require "tasks/pinned_release"

class PinnedReleaseTest < Minitest::Test
  include PinText

  def initialize(name)
    super
    @release = PinnedRelease.new("0.3.0", NEW_COMMIT)
  end

  def test_raises_a_pin_to_the_commit_and_version
    assert_equal raised, @release.raise_in(pin)
  end

  def test_raises_every_pin_in_a_text
    other = pin(workflow: "setdef/Cutter/.github/workflows/build-cop.yml")

    assert_equal "#{raised}text\n#{raised.sub('release', 'build-cop')}", @release.raise_in("#{pin}text\n#{other}")
  end

  def test_leaves_the_pin_of_another_project_alone
    other = "    - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1\n"

    assert_equal other, @release.raise_in(other)
  end

  def test_leaves_a_pin_at_the_version_alone
    assert_equal raised, @release.raise_in(raised)
  end

  def test_never_lowers_a_pin
    newer = pin(commit: "f" * 40, version: "0.10.0")

    assert_equal newer, @release.raise_in(newer)
  end
end
