# frozen_string_literal: true

require "test_helper"
require "support/lockfile_pins_test_case"

class LockfilePinClaimsTest < LockfilePinsTestCase
  def test_leaves_a_pin_to_the_projects_own_declaration_of_its_line
    own = { "path" => "Gemfile.lock", "below" => "receipt (", "before" => "  invoice (= ", "after" => ")" }

    assert_equal 3, listed(LOCK, LISTED, own).files.size
    assert_includes written(LOCK, LISTED, own, version: BETA), "\n      invoice (= 2.0.0-beta.1)\n"
  end

  def test_says_on_which_line_a_pin_states_the_release_before
    lock = LOCK.gsub("invoice (0.3.2)", "invoice (0.4.0)")

    assert_equal ["Gemfile.lock states 0.3.2 on line 10"], listed(lock, LISTED).other_than(BUMP.version).map(&:to_s)
  end

  def test_says_every_line_on_which_a_pin_states_it
    lock = "#{LOCK.gsub('invoice (0.3.2)', 'invoice (0.4.0)')}      invoice (= 0.4.0)\n      invoice (= 0.3.2)\n"
    behind = listed(lock, LISTED).other_than(BUMP.version)

    assert_equal ["Gemfile.lock states 0.3.2 on lines 10 and 17"], behind.map(&:to_s)
  end

  def test_finds_the_pins_of_a_lockfile_no_setting_lists
    hold("invoice.gemspec" => "  spec.version = '0.3.2'\n", "Gemfile.lock" => LOCK)

    assert_equal ["invoice.gemspec", *["Gemfile.lock"] * 3], found
  end
end
