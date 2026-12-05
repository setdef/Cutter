# frozen_string_literal: true

require "test_helper"
require "support/raised_pins_test_case"

class RaisedPinsTest < RaisedPinsTestCase
  def test_writes_the_raised_pin_and_leaves_the_commit_to_the_branch_commit
    pins = pinned(pin)

    assert_nil pins.write
    assert_equal raised, File.binread(path("README.md"))
  end

  def test_has_nothing_to_write_when_no_pin_is_lower_than_the_release
    assert_equal RaisedPins::UNCHANGED, pinned(raised).write
  end

  def test_names_the_pins_as_what_changed_the_files
    assert_equal "the pins", pinned(pin).source
  end
end
