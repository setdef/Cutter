# frozen_string_literal: true

require "test_helper"
require "cutter/folder"
require "cutter/github/error"
require "cutter/recipes/preview"
require "cutter/recipes/releases"
require "support/fake_release_files"
require "support/recipes_run"

class RecipesPreviewTest < Minitest::Test
  def test_says_that_it_cant_tell_when_github_lists_no_releases
    files = FakeReleaseFiles.new({ "" => Cutter::GitHub::Error.new("GitHub answered 502") })
    published = Cutter::Recipes::Releases.new("acme/invoice", files)

    summary = RecipesRun.stepping do |step|
      Cutter::Recipes::Preview.new("Homebrew", step).show(Cutter::Folder.new("nowhere"), published)
    end.last

    assert_equal "Cutter can't tell what it would publish to Homebrew: GitHub answered 502\n", summary
  end
end
