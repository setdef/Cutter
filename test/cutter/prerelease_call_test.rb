# frozen_string_literal: true

require "test_helper"
require "support/prerelease_scenario"

class PrereleaseCallTest < Minitest::Test
  RELEASED = InvoiceRepository::RELEASED

  def test_calls_for_the_first_pre_release_of_the_next_major_version
    assert_equal "2.0.0-beta.1", PrereleaseScenario.called(PrereleaseScenario.github({ "v1.4.0" => RELEASED }))
  end

  def test_numbers_the_next_pre_release_from_the_projects_tags
    tags = { "v1.4.0" => RELEASED, "v2.0.0-beta.1" => RELEASED, "v2.0.0-beta.2" => "f" * 40 }
    github = PrereleaseScenario.github(tags)

    assert_equal "2.0.0-beta.3", PrereleaseScenario.called(github)
  end

  def test_orders_the_numbers_as_numbers
    tags = { "v1.4.0" => RELEASED, **(1..10).to_h { ["v2.0.0-beta.#{it}", RELEASED] } }

    assert_equal "2.0.0-beta.11", PrereleaseScenario.called(PrereleaseScenario.github(tags))
  end

  def test_calls_for_a_minor_version_for_a_breaking_entry_before_the_first_stable_release
    assert_equal "0.4.0", PrereleaseScenario.called(PrereleaseScenario.github({ "v0.3.2" => RELEASED }))
  end

  def test_calls_for_0_1_0_with_no_release_before
    assert_equal "0.1.0", PrereleaseScenario.called(PrereleaseScenario.github({}))
  end

  def test_calls_for_a_minor_version_as_without_the_setting
    github = PrereleaseScenario.github({ "v1.4.0" => RELEASED },
                                       files: { ["CHANGELOG.md", InvoiceRepository::TAGGED] => ADDED })

    assert_equal "1.5.0", PrereleaseScenario.called(github)
  end

  ADDED = "## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n\n### Fixed\n\n" \
          "- `invoice void` no longer fails on an invoice with no lines.\n"
end
