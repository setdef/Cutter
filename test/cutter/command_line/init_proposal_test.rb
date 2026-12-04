# frozen_string_literal: true

require "test_helper"
require "support/init_packages_test_case"

class InitProposalTest < InitPackagesTestCase
  def test_gives_a_package_whose_tags_have_no_prefix_its_folders_name
    retag
    answer("2\n")

    assert_equal ["#{QUESTION.sub(', and tags with the prefixes invoice/ and receipt/', '')}#{PROMPT}",
                  "#{SCHEMA}#{PACKAGES}"],
                 init.values_at(2, 3)
  end

  def test_matches_a_tag_prefix_to_the_folder_of_a_changelog
    retag("gems/invoice/v0.1.0", "receipt-v0.1.0")
    answer("2\n")

    assert_equal "#{SCHEMA}#{PACKAGES.sub('"invoice/"', '"gems/invoice/"').sub('"receipt/"', '"receipt-"')}",
                 init.last
  end

  def test_names_a_package_by_its_whole_folder_when_two_folders_share_a_name
    remove("gems/receipt/CHANGELOG.md")
    add("apps/invoice/CHANGELOG.md" => "# Changelog\n")
    retag
    answer("2\n")

    assert_match(%r{prefix: "apps/invoice/"\n.*\n.*prefix: "gems/invoice/"}, init.last)
  end
end
