# frozen_string_literal: true

require "test_helper"
require "json"
require "support/lint_entries_test_case"

class LintEntriesTest < LintEntriesTestCase
  COUNT = "version-files[0], whose paths are gems/*/needs.yml, covers 2 places in 1 file.\n"
  SUM = "No problems in .config/cutter.yml, CHANGELOG.md.\n"
  PLACES = "gems/receipt/needs.yml:2:13: invoice 0.3.2\ngems/receipt/needs.yml:2:32: invoice 0.3.2\n"

  def test_says_how_many_places_each_entry_covers
    assert_equal [0, "#{COUNT}#{SUM}"], lint
  end

  def test_lists_the_places_when_asked
    assert_equal [0, "#{PLACES}#{COUNT}#{SUM}"], lint("--places")
  end

  def test_leaves_the_places_alone_when_quiet
    assert_equal [0, PLACES], lint("--places", "--quiet")
  end

  def test_writes_them_as_text_for_github
    assert_equal [0, "#{PLACES}#{COUNT}#{SUM}"], lint("--places", "--format", "github")
  end

  def test_writes_them_in_the_document
    place = { "file" => NEEDS, "line" => 2, "column" => 13, "version" => "0.3.2", "package" => "invoice" }

    assert_equal [[{ "entry" => "version-files[0]", "pattern" => "gems/*/needs.yml", "places" => 2, "files" => 1 }],
                  [place, place.merge("column" => 32)]],
                 JSON.parse(lint("--places", "--json").last).values_at("entries", "places")
  end
end
