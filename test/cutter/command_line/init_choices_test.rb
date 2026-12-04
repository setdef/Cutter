# frozen_string_literal: true

require "test_helper"
require "support/init_packages_test_case"

class InitChoicesTest < InitPackagesTestCase
  def test_offers_one_project_alone_when_no_package_could_be_named
    remove("gems/invoice/CHANGELOG.md")
    remove("gems/receipt/CHANGELOG.md")
    answer("2\n1\n")

    assert_equal(["Answer 1: Answer 1: ", "#{SCHEMA}{}\n"], init.values_at(2, 3).then { [it[0][/Answer.*/], it[1]] })
  end

  def test_refuses_when_it_can_offer_nothing
    remove("CHANGELOG.md")
    add("my gem/CHANGELOG.md" => "# Changelog\n")
    retag
    answer("1\n")

    assert_equal [2, "", "cutter: the repository has 3 changelogs, and cutter init can't name its packages; " \
                         "pass --changelog PATH for one project, or --package PREFIX=CHANGELOG for each package\n",
                  nil],
                 init
  end

  def test_offers_packages_alone_without_a_changelog_at_the_root
    remove("CHANGELOG.md")
    answer("1\n")

    _, _, err, written = init

    assert_equal ["Does it release\n  1  packages apart", "Answer 1: ", "#{SCHEMA}#{PACKAGES}"],
                 [err[/Does.*\n.*apart/], err[/Answer.*/], written]
  end
end
