# frozen_string_literal: true

require "test_helper"
require "support/paths_entry_test_case"

class PathsEntryAloneTest < PathsEntryTestCase
  def test_covers_the_version_cutter_wrote_before_a_run_released_it
    # No file listed with a path states the version, as in a project of pages.
    hold("docs/a.md" => page("0.3.3"))

    assert_equal ["docs/a.md states 0.3.3 on line 1"], behind(DOCS)
  end

  def test_sees_a_version_a_person_raised
    hold("docs/a.md" => page("1.0.0"))

    assert_equal(["docs/a.md states 1.0.0 on line 1"], stated(DOCS).ahead_of(NEXT.version).map(&:to_s))
  end

  def test_reads_no_place_that_states_no_version_of_cutters_form
    hold("docs/a.md" => page("1.0"))

    assert_equal ["version-files[0], whose paths are docs/**/*.md, covers no place that states 0.3.2"], behind(DOCS)
  end

  def test_names_an_entry_that_covers_no_place
    hold("docs/a.md" => page("0.2.0"))

    assert_equal ["version-files[0], whose paths are docs/**/*.md, covers no place that states 0.3.2"], behind(DOCS)
  end

  def test_writes_nothing_before_the_projects_first_release
    hold("docs/a.md" => page("0.2.0"))

    assert_empty stated(DOCS, before: Before.new(COMMIT, nil)).to_a
  end

  def test_names_an_entry_that_covers_no_version_before_the_first_release
    hold("docs/a.md" => "No tag yet.\n")

    assert_equal ["version-files[0], whose paths are docs/**/*.md, covers no place that states a version"],
                 stated(DOCS, before: Before.new(COMMIT, nil)).to_a.map(&:to_s)
  end
end
