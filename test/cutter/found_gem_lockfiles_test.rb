# frozen_string_literal: true

require "test_helper"
require "support/found_files_test_case"

class FoundGemLockfilesTest < FoundFilesTestCase
  def test_finds_a_gems_lines_in_the_lockfile_at_its_root
    hold("lib/invoice/version.rb" => ruby("0.3.2"), "Gemfile.lock" => GEMFILE_LOCK)

    assert_equal ["lib/invoice/version.rb", "Gemfile.lock", "Gemfile.lock"], found
  end

  def test_names_a_gem_by_the_folders_of_its_version_file
    hold("lib/invoice/tools/version.rb" => ruby("0.3.2"),
         "Gemfile.lock" => GEMFILE_LOCK.gsub("invoice (", "invoice-tools ("))

    assert_equal ["lib/invoice/tools/version.rb", "Gemfile.lock", "Gemfile.lock"], found
  end

  def test_finds_the_lockfile_beside_a_gemspec_that_states_the_version
    hold("gems/invoice/invoice.gemspec" => "Gem::Specification.new do |spec|\n  spec.version = '0.3.2'\nend\n",
         "gems/invoice/Gemfile.lock" => GEMFILE_LOCK)

    assert_equal ["gems/invoice/invoice.gemspec", "gems/invoice/Gemfile.lock", "gems/invoice/Gemfile.lock"], found
  end

  def test_takes_only_the_lines_of_a_lockfile_that_state_the_release_before
    hold("lib/invoice/version.rb" => ruby("0.3.2"),
         "Gemfile.lock" => GEMFILE_LOCK.sub("  invoice (0.3.2)\n  rake", "  invoice (0.3.1)\n  rake"))

    assert_equal ["lib/invoice/version.rb", "Gemfile.lock"], found
  end

  def test_finds_no_lockfile_for_a_version_file_outside_a_gems_lib
    hold("version.rb" => ruby("0.3.2"), "Gemfile.lock" => GEMFILE_LOCK)

    assert_equal ["version.rb"], found
  end
end
