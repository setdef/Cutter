# frozen_string_literal: true

require "test_helper"
require "support/lockfile_pins_test_case"

class LockfilePinsTest < LockfilePinsTestCase
  def test_writes_the_version_where_another_gem_requires_the_declared_one
    assert_equal LOCK.gsub(/ invoice \((= )?0\.3\.2\)/) { it.sub("0.3.2", "0.4.0") }, written(LOCK, LISTED)
  end

  def test_leaves_a_gem_that_requires_another_version_of_it
    lock = LOCK.sub("invoice (= 0.3.2)", "invoice (= 0.3.1)")

    assert_includes written(lock, LISTED), "\n      invoice (= 0.3.1)\n"
  end

  def test_writes_a_pin_that_states_the_version_the_lockfile_itself_states
    # Cutter wrote 0.3.3 in a version commit, and no run has released it.
    lock = LOCK.gsub("invoice (0.3.2)", "invoice (0.3.3)").sub("invoice (= 0.3.2)", "invoice (= 0.3.3)")

    assert_includes written(lock, LISTED), "\n      invoice (= 0.4.0)\n"
  end

  def test_writes_a_pin_before_the_projects_first_release
    hold("Gemfile.lock" => LOCK)
    project = Cutter::FileSettings.new("version-files" => [LISTED]).packages.to_a.fetch(0)
    stated = project.files_at(github, Before.new(COMMIT, nil), Cutter::TargetVersions.new(BUMP.version)).versions

    assert_equal %w[0.3.2 0.3.2 0.3.2], stated
  end
end
