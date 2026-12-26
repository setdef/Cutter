# frozen_string_literal: true

require "test_helper"
require "support/shared_entry_test_case"

class SharedEntryTest < SharedEntryTestCase
  GEM = "gems/invoice/lib/invoice/version.rb"
  LISTING = [PACKAGES[0].merge("version-files" => [{ "path" => GEM, "kind" => "version.rb" }])].freeze

  def test_covers_each_packages_places_and_no_other_packages
    hold("gems/report/needs.yml" => LISTS)

    assert_equal [["gems/report/needs.yml states 0.3.2 on line 1"], ["gems/report/needs.yml states 0.3.2 on line 2"]],
                 [behind(NEEDS), behind(NEEDS, at: 1)]
  end

  def test_covers_beside_the_files_a_package_lists_or_cutter_finds
    hold(GEM => ruby("0.3.2"), "gems/report/needs.yml" => LISTS)
    paths = [PACKAGES, LISTING].map { |packages| stated(NEEDS, packages:).files.map(&:path).sort }

    assert_equal [[GEM, "gems/report/needs.yml"]] * 2, paths
  end

  def test_puts_the_packages_name_in_the_paths_and_the_text_below
    page = "## pdf-invoice\n0.3.2\n## invoice-pdf\n0.3.2\n## invoice\n0.3.2\n"
    hold("docs/invoice/a.md" => page, "docs/pdf-invoice/a.md" => page)
    entry = { "paths" => "docs/{package}/*.md", "below" => "## {package}", "before" => "", "after" => "" }

    assert_equal ["docs/invoice/a.md states 0.3.2 on line 6"], behind(entry)
  end

  def test_takes_no_place_whose_name_goes_on_after_the_packages
    hold("PINS" => "0.3.2 invoice-pdf\n0.3.2 invoice\n0.3.2 invoice, and tax\n")

    assert_equal ["PINS states 0.3.2 on lines 2 and 3"],
                 behind({ "paths" => "PINS", "before" => "", "after" => " {package}" })
  end

  def test_stands_for_a_prefix_without_its_slash_alone
    hold("PINS" => "gems/invoice 0.3.2\ntax- 0.3.2\n")
    packages = %w[gems/invoice/ tax-].map { { "prefix" => it, "changelog" => "a.md" } }
    entry = { "paths" => "PINS", "before" => "{package} ", "after" => "" }

    assert_equal [["PINS states 0.3.2 on line 1"], ["PINS states 0.3.2 on line 2"]],
                 [behind(entry, packages:), behind(entry, packages:, at: 1)]
  end
end
