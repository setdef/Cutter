# frozen_string_literal: true

require "test_helper"
require "cutter/folder"
require "cutter/recipes/preview"
require "support/artifact_folder"
require "support/tap_test_case"

class HomebrewTapPreviewTest < TapTestCase
  BUILT = { "invoice-arm64-darwin.tar.gz" => "mac", "invoice-x86_64-linux.tar.gz" => "linux" }.freeze

  def test_says_which_formula_the_next_release_goes_in
    assert_equal "Cutter would put the next release in Formula/invoice.rb, which is at 1.2.0, for Homebrew, in " \
                 "acme/shelf.\n", previewed(BUILT)
  end

  def test_says_which_formula_it_would_write_first
    assert_equal "Cutter would write the first Formula/invoice.rb for Homebrew, in acme/shelf.\n",
                 previewed(BUILT, { "README.md" => "x" })
  end

  def test_says_what_keeps_a_formula_out
    { THERE => ->(text) { text.include?("a" * 64) ? [] : ["a fault"] },
      { "README.md" => "x" } => ->(_text) { ["a fault"] } }.each do |files, faults|
      assert_match(%r{\ACutter wouldn't publish to Homebrew, in acme/shelf: Formula/invoice\.rb: a fault, for linux},
                   previewed(BUILT, files, faults:))
    end
  end

  def test_says_that_a_file_is_missing
    assert_includes previewed(BUILT.first(1).to_h), "has no file invoice-x86_64-linux.tar.gz"
  end

  def test_says_that_nothing_is_for_homebrew
    assert_equal "The artifact holds no file that a program is installed from.\n",
                 previewed({ "invoice-1.3.0.gem" => "gem" }, { "README.md" => "x" })
  end

  def test_says_that_a_name_has_the_version_when_that_leaves_no_first_formula
    built = { "invoice-1.3.0-x86_64-linux.tar.gz" => "linux" }

    assert_equal "Cutter wouldn't publish to Homebrew, in acme/shelf: the name invoice-1.3.0-x86_64-linux.tar.gz " \
                 "has the version before the platform; name the archive without it, or write the first formula by " \
                 "hand.\n", previewed(built, { "README.md" => "x" })
  end

  def self.published = Cutter::Recipes::Releases.new("acme/invoice", FakeReleaseFiles.new({}))

  private

  def previewed(built, files = THERE, **given)
    RecipeServer.serve(files) do |server|
      said = show(built, TapTestCase.place(server, USUAL.merge(given)), HomebrewTapPreviewTest.published)

      assert_equal 1, server.shas.size
      said
    end
  end

  def show(built, place, published)
    ArtifactFolder.open(built) do |path|
      folder = Cutter::Folder.new(path)
      RecipesRun.stepping { Cutter::Recipes::Preview.new(place, it).show(folder, published) }.last
    end
  end
end
