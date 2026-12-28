# frozen_string_literal: true

require "test_helper"
require "support/app_source_test_case"
require "support/scratch_repository"

class AppSourceTest < AppSourceTestCase
  def test_stamps_the_version_of_a_release
    write("0.9.0")

    assert_equal "cutter 0.9.0\n", cutter("--version").first
  end

  def test_stamps_the_start_of_the_commit_as_the_version_of_a_build_no_release_names
    write("")

    assert_equal "cutter 0123456\n", cutter("--version").first
  end

  def test_stamps_the_release_that_init_pins
    write("0.9.0")
    out, = ScratchRepository.open({ "CHANGELOG.md" => "# Changelog\n" }) { cutter("init", "-C", it, "--dry-run") }

    assert_includes out, "prepare.yml@v0.9.0\n"
  end

  def test_stamps_the_commit_that_init_pins_in_a_build_no_release_names
    write("")
    out, = ScratchRepository.open({ "CHANGELOG.md" => "# Changelog\n" }) { cutter("init", "-C", it, "--dry-run") }

    assert_includes out, "setdef/Cutter/#{COMMIT}/schema/cutter.schema.json"
  end

  def test_gives_fledge_the_apps_settings_and_the_version_of_a_release
    write("0.9.0")

    assert_equal "#{File.binread(File.join(ROOT, AppSource::SETTINGS))}version \"0.9.0\"\n", settings
  end

  def test_gives_fledge_no_version_for_a_build_no_release_names
    write("")

    assert_equal File.binread(File.join(ROOT, AppSource::SETTINGS)), settings
  end

  def test_holds_the_program_its_code_and_the_licenses_alone
    write("0.9.0")

    assert_equal %w[LICENSES exe fledge.kdl lib], entries
  end
end
