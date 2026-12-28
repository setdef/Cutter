# frozen_string_literal: true

require "test_helper"
require "support/prerelease_scenario"

class PrereleaseNewsTest < Minitest::Test
  TAGGED = InvoiceRepository::TAGGED

  def test_takes_the_notes_since_the_last_release_without_a_prerelease_part
    assert_equal %w[Added Changed], PrereleaseScenario.news(PrereleaseScenario.three).changes.map(&:heading)
  end

  def test_counts_what_is_new_since_the_last_pre_release
    assert_equal "1 new entry under Unreleased, under Added",
                 PrereleaseScenario.news(PrereleaseScenario.three).described
  end

  def test_lists_nothing_new_since_the_last_pre_release
    same = { ["CHANGELOG.md", InvoiceRepository::RELEASED] => InvoiceChangelog::TAGGED }
    github = PrereleaseScenario.three(files: same)

    assert_equal "CHANGELOG.md at #{TAGGED[0, 7]} lists nothing new since v2.0.0-beta.1",
                 PrereleaseScenario.problem(github)
  end

  def test_finds_something_new_for_the_major_version_a_person_tags_on_a_pre_releases_commit
    assert_nil PrereleaseScenario.major.problem
  end

  def test_calls_for_the_major_version_a_person_tags_on_a_pre_releases_commit
    assert_nil Cutter::ChangelogCalls.of(PrereleaseScenario.major).refusal(PrereleaseScenario::PROJECT.tag("v2.0.0"))
  end

  def test_lists_every_entry_since_the_last_full_release_in_the_major_versions_notes
    assert_equal %w[Added Changed], PrereleaseScenario.major.changes.map(&:heading)
  end

  def test_refuses_a_tag_of_another_version
    tag = PrereleaseScenario::PROJECT.tag("v3.0.0")

    assert_equal "CHANGELOG.md at #{TAGGED[0, 7]} calls for 2.0.0, not 3.0.0",
                 Cutter::ChangelogCalls.of(PrereleaseScenario.news(PrereleaseScenario.three, tag)).refusal(tag)
  end
end
