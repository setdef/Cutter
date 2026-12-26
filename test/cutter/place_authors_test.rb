# frozen_string_literal: true

require "test_helper"
require "cutter/place_authors"
require "cutter/version_file"
require "support/past_test_case"

class PlaceAuthorsTest < PastTestCase
  def test_gives_the_version_of_the_release_under_the_one_that_cutter_wrote
    write("0.5.0")

    assert_equal %w[0.3.2], chosen("0.5.0")
  end

  def test_gives_a_persons_version_under_the_one_that_cutter_wrote
    trunk.push({ FILE => %(V = "0.4.5"\n) })
    write("0.5.0")

    assert_equal %w[0.4.5], chosen("0.5.0")
  end

  def test_passes_over_a_line_that_moved_with_its_version
    write("0.5.0")
    trunk.push({ FILE => %(# The version.\nV = "0.5.0" # kept\n) })

    assert_equal %w[0.3.2], chosen("0.5.0")
  end

  def test_follows_a_merge_to_the_side_that_has_the_version
    write("0.5.0")
    trunk.pull_onto({ "README.md" => "# Mine\n" })

    assert_equal %w[0.3.2], chosen("0.5.0")
  end

  def test_takes_the_version_in_a_renamed_file_for_a_persons
    write("0.5.0")
    trunk.rename(FILE, "lib/total.rb")

    assert_equal %w[0.5.0], chosen("0.5.0", "lib/total.rb")
  end

  def test_gives_a_version_that_a_person_wrote_over_cutters
    trunk.push({ FILE => %(V = "0.4.5"\n) })
    write("0.5.0")
    trunk.push({ FILE => %(V = "0.6.0"\n) })

    assert_equal %w[0.6.0], chosen("0.6.0")
  end

  private

  def chosen(version, path = FILE)
    file = Cutter::VersionFile.declared("path" => path, "before" => 'V = "', "after" => '"').first
    Cutter::PlaceAuthors.new(past, authors, file).chosen(version, tip).map(&:to_s)
  end
end
