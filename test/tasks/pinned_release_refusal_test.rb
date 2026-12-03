# frozen_string_literal: true

require "test_helper"
require "support/pin_text"
require "tasks/pinned_release"

class PinnedReleaseRefusalTest < Minitest::Test
  include PinText

  def test_refuses_a_commit_that_is_not_forty_hexadecimal_digits
    error = assert_raises(ArgumentError) { PinnedRelease.new("0.3.0", "4035B18") }

    assert_equal "a commit is 40 lowercase hexadecimal digits, not \"4035B18\"", error.message
  end

  def test_refuses_a_version_that_is_not_three_numbers
    error = assert_raises(ArgumentError) { PinnedRelease.new("0.3", NEW_COMMIT) }

    assert_equal "a version is three numbers with dots, not \"0.3\"", error.message
  end
end
