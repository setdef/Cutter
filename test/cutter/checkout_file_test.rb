# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/checkout_file"

class CheckoutFileTest < Minitest::Test
  FILES = { "CHANGELOG.md" => "## [Unreleased]\n", "docs/CHANGELOG.md" => "## [Unreleased]\n" }.freeze

  def initialize(name)
    super
    @links = {}
  end

  def test_has_no_problem_with_a_file
    assert_nil problem_of("docs/CHANGELOG.md")
  end

  def test_says_a_missing_file_does_not_exist
    assert_equal "does not exist", problem_of("docs/CHANGES.md")
  end

  def test_says_a_folder_is_not_a_file
    assert_equal "is not a file", problem_of("docs")
  end

  def test_says_a_name_with_a_backslash_is_not_a_file
    # Windows takes the backslash for a separator, and a path from outside
    # must mean the same file everywhere.
    assert_equal "is not a file", problem_of("docs\\CHANGELOG.md")
  end

  def test_says_a_symbolic_link_is_one
    @links["CHANGES.md"] = "CHANGELOG.md"

    assert_equal "is a symbolic link, or is in a folder that is one, and Cutter reads and writes no changelog " \
                 "through one", problem_of("CHANGES.md")
  end

  def test_says_a_file_in_a_linked_folder_is_under_a_symbolic_link
    @links["notes"] = "docs"

    assert_match(/\Ais a symbolic link, or is in a folder that is one/, problem_of("notes/CHANGELOG.md"))
  end

  def test_gives_no_place_for_a_file_with_a_problem
    ArtifactFolder.open(FILES) { |root| assert_nil Cutter::CheckoutFile.new(root, "docs").place }
  end

  private

  def problem_of(path)
    ArtifactFolder.open(FILES) do |root|
      link(root)
      Cutter::CheckoutFile.new(root, path).problem
    end
  end

  def link(root) = @links.each { |name, target| File.symlink(File.join(root, target), File.join(root, name)) }
end
