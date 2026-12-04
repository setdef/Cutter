# frozen_string_literal: true

require "test_helper"
require "support/init_packages_test_case"

class InitQuestionTest < InitPackagesTestCase
  def test_asks_whether_the_repository_releases_one_project_or_packages
    answer("2\n")

    assert_equal [0, "#{QUESTION}#{PROMPT}", "#{SCHEMA}#{PACKAGES}"], init.values_at(0, 2, 3)
  end

  def test_takes_one_project_with_the_changelog_at_the_root
    answer("1\n")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_asks_again_for_an_answer_that_is_no_choice
    answer("x\n3\n2\n")

    assert_equal ["#{QUESTION}#{PROMPT}#{PROMPT}#{PROMPT}", "#{SCHEMA}#{PACKAGES}"], init.values_at(2, 3)
  end

  def test_refuses_when_standard_input_ends_with_no_answer
    answer("")

    assert_equal [2, "#{QUESTION}#{PROMPT}\ncutter: it got no answer; pass --changelog PATH for one project, " \
                     "or --package PREFIX=CHANGELOG for each package\n", nil],
                 init.values_at(0, 2, 3)
  end

  def test_asks_nothing_when_standard_input_is_no_terminal
    assert_equal [2, "", "cutter: the repository has 3 changelogs, and tags with the prefixes invoice/ and " \
                         "receipt/, so it may release packages apart; pass --changelog PATH for one project, or " \
                         "--package PREFIX=CHANGELOG for each package\n", nil],
                 init
  end

  def test_asks_nothing_with_no_input
    answer("2\n")

    assert_equal 2, init("--no-input").first
  end

  def test_names_one_prefix_and_three_changelogs_in_a_list
    add("gems/ledger/CHANGELOG.md" => "# Changelog\n")
    retag("invoice/v0.1.0", "invoice/v0.2.0")

    assert_includes init[2], "the repository has 4 changelogs, and tags with the prefix invoice/, so"
  end

  def test_names_three_prefixes_in_a_list
    tag("ledger/v0.1.0")

    assert_includes init[2], "with the prefixes invoice/, ledger/, and receipt/, so"
  end
end
