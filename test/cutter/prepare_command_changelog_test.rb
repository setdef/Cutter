# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandChangelogTest < PrepareTestCase
  SETTINGS = ".config/cutter.yml"

  def test_leaves_the_heading_that_a_person_wrote_for_the_version
    written = "#{InvoiceChangelog::TAGGED}\n## [0.4.0] - 2026-11-20\n\n### Added\n\n- PDF.\n"
    held({ "CHANGELOG.md" => written })
    prepare

    assert_equal ["VERSION = \"0.4.0\"\n", written], made.files.values_at("lib/version.rb", "CHANGELOG.md")
  end

  def test_makes_no_commit_for_a_beta_that_no_file_states
    held({ SETTINGS => "breaking: pre-release\n", "lib/version.rb" => nil }, tags: { "v1.4.0" => RELEASED },
                                                                             releases: ["v1.4.0"])
    prepare

    assert_equal [[], checkout.tip, "2.0.0-beta.1"], [pushed, *outputs.values_at("commit", "version")]
  end

  def test_says_where_to_give_the_path_of_a_changelog_that_is_elsewhere
    held({ "CHANGELOG.md" => nil })
    prepare

    assert_includes summary, "CHANGELOG.md at c0ffee0 does not exist; give your changelog's path in " \
                             ".config/cutter.yml, as the changelog setting, or for a package as its changelog " \
                             "under packages"
  end

  def test_says_what_keeps_it_from_reading_the_changelog
    held({ "CHANGELOG.md" => "# Changelog\n" })

    assert_equal 0, prepare
    assert_left_alone("Cutter can't tell what c0ffee0 would release as: CHANGELOG.md at c0ffee0 has no " \
                      "## [Unreleased] heading")
  end

  def test_leaves_a_branch_alone_whose_changelog_lists_nothing_new
    held({ "CHANGELOG.md" => InvoiceChangelog::RELEASED })

    assert_equal 0, prepare
    assert_left_alone("Nothing to release")
  end
end
