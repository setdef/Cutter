# frozen_string_literal: true

require "test_helper"
require "support/lint_entries_test_case"

class LintPlacesFoundTest < LintEntriesTestCase
  GEM = "lib/invoice/version.rb"
  RAISED = %(VERSION = "1.0.0"\n)

  def initialize(name)
    super
    # A project whose settings say nothing of its version files.
    @files = { "CHANGELOG.md" => CHANGELOG, GEM => %(VERSION = "0.3.2"\n) }
    @tags = ["v0.3.2", "v0.4.0-beta.1", "other"]
  end

  def test_lists_the_places_cutter_finds_with_no_setting
    assert_equal [0, "lib/invoice/version.rb:1:12: 0.3.2\n"], lint("--places", "-q")
  end

  def test_lists_a_place_a_person_raised_since_the_release
    # The tree of v0.3.2 states 0.3.2 there, and the file on disk 1.0.0.
    assert_equal([0, "lib/invoice/version.rb:1:12: 1.0.0\n"],
                 lint("--places", "-q") { |root| File.binwrite(File.join(root, GEM), RAISED) })
  end

  def test_lists_none_in_a_clone_with_no_tags
    @tags = []

    assert_equal [0, ""], lint("--places", "-q")
  end

  def test_finds_a_file_that_a_release_beside_the_branch_has_not_reached_yet
    assert_equal [0, "lib/invoice/version.rb:1:12: 0.3.2\n"], after_a_release_beside_the_branch
  end

  def test_finds_a_file_that_a_release_beside_the_branch_has_reached
    hold("CHANGELOG.md" => "#{CHANGELOG}\n## [0.4.0] - 2026-12-27\n", GEM => %(VERSION = "0.4.0"\n))

    assert_equal [0, "lib/invoice/version.rb:1:12: 0.4.0\n"], after_a_release_beside_the_branch
  end

  def test_finds_no_file_that_only_the_released_tree_has
    assert_equal([0, ""], lint("--places", "-q") { |root| File.delete(File.join(root, GEM)) })
  end

  private

  def after_a_release_beside_the_branch
    lint("--places", "-q") do |root|
      TaggedRepository.new(root).beside("chore: write v0.4.0 into the version files", "v0.4.0")
    end
  end
end
