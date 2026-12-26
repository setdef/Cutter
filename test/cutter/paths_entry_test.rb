# frozen_string_literal: true

require "test_helper"
require "support/paths_entry_test_case"

class PathsEntryTest < PathsEntryTestCase
  def test_covers_every_place_that_states_the_release_before_in_each_file_the_paths_match
    once = page("0.3.2")
    hold("docs/a.md" => page("0.3.2", "0.3.2"), "docs/how-to/b.md" => once, "README.md" => once)

    assert_equal ["docs/a.md states 0.3.2 on lines 1 and 2", "docs/how-to/b.md states 0.3.2 on line 1"], behind(DOCS)
  end

  def test_writes_each_place_and_leaves_one_a_person_set_to_another_version
    text = %(#{page('0.3.2', '0.2.0')}tag: "v0.3.2", tag: "v0.3.2"\n)
    hold("docs/a.md" => text)
    written = stated(DOCS).files.fetch(0).written(text, NEXT.version)

    assert_equal %(#{page('0.4.0', '0.2.0')}tag: "v0.4.0", tag: "v0.4.0"\n), written
  end

  def test_covers_only_places_below_the_line_it_looks_below
    hold("docs/a.md" => ["", "## Install\n", "## Older\n"].map { "#{it}#{page('0.3.2')}" }.join)

    assert_equal ["docs/a.md states 0.3.2 on line 3"], behind(DOCS.merge("below" => "## Install"))
  end

  def test_covers_a_place_that_states_the_version_the_projects_files_state
    # Cutter wrote 0.3.3, and a new entry calls for 0.4.0 before its release.
    hold("lib/invoice/version.rb" => ruby("0.3.3"), "docs/a.md" => page("0.3.3", "0.3.4"))

    assert_equal ["lib/invoice/version.rb states 0.3.3", "docs/a.md states 0.3.3 on line 1"], behind(GEM, DOCS)
  end

  def test_leaves_a_line_the_project_lists_itself_to_its_own_entry
    hold("docs/a.md" => page("0.3.2", "0.3.2"))
    own = { "path" => "docs/a.md", "before" => 'tag: "v', "after" => '"' }

    assert_equal ["docs/a.md states 0.3.2", "docs/a.md states 0.3.2 on line 2"], behind(own, DOCS)
  end
end
