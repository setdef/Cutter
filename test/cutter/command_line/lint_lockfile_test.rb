# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"
require "support/lockfile_texts"

class LintLockfileTest < LintTestCase
  LOCK = LockfileTexts::GEMFILE_LOCK
  LISTED = <<~YAML
    version-files:
      - path: lib/invoice/version.rb
        kind: version.rb
  YAML
  PACKAGED = <<~YAML
    packages:
      - prefix: receipt/
        changelog: CHANGELOG.md
      - prefix: invoice/
        changelog: CHANGELOG.md
        version-files:
          - path: gems/invoice/lib/invoice/version.rb
            kind: version.rb
  YAML
  PROBLEM = "version-files lists lib/invoice/version.rb and not Gemfile.lock, which states invoice's version, " \
            "so Bundler refuses to install from it once Cutter raises the version; add path: Gemfile.lock " \
            "with kind: Gemfile.lock and name: invoice"
  FOUND = [1, ".config/cutter.yml:1:1: #{PROBLEM}\n1 problem in 1 file.\n", ""].freeze

  def initialize(name)
    super
    # Each version file that a test's settings list.
    ruby = %(VERSION = "0.3.2"\n)
    add("lib/invoice/version.rb" => ruby, "gems/invoice/lib/invoice/version.rb" => ruby, "lib/version.rb" => ruby,
        "invoice.gemspec" => "  spec.version = '0.3.2'\n")
  end

  def test_reports_a_tracked_lockfile_that_the_version_files_leave_out
    add(SETTINGS => LISTED, "Gemfile.lock" => LOCK)

    assert_equal FOUND, lint
  end

  def test_reads_a_lockfile_with_crlf_line_ends
    add(SETTINGS => LISTED, "Gemfile.lock" => LOCK.gsub("\n", "\r\n"))

    assert_equal FOUND, lint
  end

  def test_reports_it_for_a_gem_whose_gemspec_is_listed
    add(SETTINGS => "version-files:\n  - path: invoice.gemspec\n    kind: gemspec\n", "Gemfile.lock" => LOCK)

    assert_includes lint[1], "lists invoice.gemspec and not Gemfile.lock"
  end

  def test_passes_a_lockfile_listed_by_its_kind
    add(SETTINGS => "#{LISTED}  - path: Gemfile.lock\n    kind: Gemfile.lock\n    name: invoice\n",
        "Gemfile.lock" => LOCK)

    assert_passes
  end

  def test_passes_a_lockfile_listed_by_the_text_around_its_line
    add(SETTINGS => "#{LISTED}  - path: Gemfile.lock\n    before: \"    invoice (\"\n    after: \")\"\n",
        "Gemfile.lock" => LOCK)

    assert_passes
  end

  def test_passes_a_lockfile_whose_line_an_entry_with_paths_covers
    add(SETTINGS => "#{LISTED}  - paths: \"*.lock\"\n    before: \"    invoice (\"\n    after: \")\"\n",
        "Gemfile.lock" => LOCK)

    assert_equal 0, lint.first
  end

  def test_reports_a_lockfile_listed_for_another_gem_alone
    add(SETTINGS => "#{LISTED}  - path: Gemfile.lock\n    kind: Gemfile.lock\n    name: rake\n",
        "Gemfile.lock" => LOCK)

    assert_equal FOUND, lint
  end

  def test_passes_a_lockfile_git_does_not_track
    add(SETTINGS => LISTED)

    assert_passes
  end

  def test_passes_a_lockfile_that_does_not_state_the_gems_version
    add(SETTINGS => LISTED, "Gemfile.lock" => "GEM\n  specs:\n    invoice (0.3.2)\n")

    assert_passes
  end

  def test_passes_a_lockfile_of_a_gem_in_another_folder
    add(SETTINGS => LISTED, "Gemfile.lock" => LOCK.sub("remote: .", "remote: vendor/invoice"))

    assert_passes
  end

  def test_passes_version_files_that_are_no_gems
    add(SETTINGS => "version-files:\n  - path: lib/version.rb\n    kind: version.rb\n", "Gemfile.lock" => LOCK)

    assert_passes
  end

  def test_passes_settings_that_list_no_version_files
    add(SETTINGS => "version-files: []\n", "Gemfile.lock" => LOCK)

    assert_passes
  end

  def test_reports_the_lockfile_at_the_root_for_the_package_that_leaves_it_out
    add(SETTINGS => PACKAGED, "Gemfile.lock" => LOCK.sub("remote: .", "remote: gems/invoice"))

    assert_includes lint[1], ".config/cutter.yml:6:5: version-files lists gems/invoice/lib/invoice/version.rb and not"
  end

  private

  def assert_passes = assert_equal([0, "No problems in .config/cutter.yml, CHANGELOG.md.\n", ""], lint)
end
