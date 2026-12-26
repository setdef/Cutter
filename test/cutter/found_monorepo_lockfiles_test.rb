# frozen_string_literal: true

require "test_helper"
require "cutter/gem_place"
require "support/lockfile_pins_test_case"

class FoundMonorepoLockfilesTest < LockfilePinsTestCase
  GEM = "gems/invoice/lib/invoice/version.rb"
  LINES = 3

  def test_finds_a_gem_and_its_pins_in_the_lockfile_at_the_repositorys_root
    hold(GEM => ruby("0.3.2"), "Gemfile.lock" => LOCK)

    assert_equal [GEM, *["Gemfile.lock"] * LINES], found
  end

  def test_finds_them_in_the_lockfile_of_another_gem
    nested = "gems/receipt/Gemfile.lock"
    hold(GEM => ruby("0.3.2"), nested => LOCK.gsub("remote: gems/", "remote: ../"))

    assert_equal [GEM, *[nested] * LINES], found
  end

  def test_leaves_a_lockfile_that_locks_the_gem_from_elsewhere
    hold(GEM => ruby("0.3.2"), "example/Gemfile.lock" => LOCK)

    assert_equal [GEM], found
  end

  def test_reads_none_but_the_gems_own_where_the_repository_has_too_many
    others = (0..Cutter::GemPlace::MOST).to_h { ["examples/#{it}/Gemfile.lock", LOCK] }
    hold(others.merge(GEM => ruby("0.3.2"), "Gemfile.lock" => LOCK))

    assert_equal [GEM], found
  end

  private

  def found = super(Cutter::Package.new("invoice/", "gems/invoice/CHANGELOG.md"))
end
