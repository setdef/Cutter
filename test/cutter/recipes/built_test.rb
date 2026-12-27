# frozen_string_literal: true

require "test_helper"
require "cutter/folder"
require "cutter/recipes/built"
require "support/artifact_folder"

class RecipesBuiltTest < Minitest::Test
  FILES = { "invoice/invoice-1.2.0.zip" => "a", "invoice/extra/notes" => "b", "gems/pdf/pdf.zip" => "c",
            "loose.zip" => "d" }.freeze

  def test_takes_each_packages_files_for_a_release_of_its_own
    assert_equal({ "gems/pdf/v1.0.0" => ["pdf.zip"], "invoice/v1.2.0" => %w[notes invoice-1.2.0.zip],
                   "v1.0.0" => ["loose.zip"] }, releases(["", "invoice/", "gems/", "gems/pdf/"]))
  end

  def test_takes_the_files_of_a_project_with_one_package_for_one_release
    assert_equal ["v1.2.0"], releases([]).keys
  end

  private

  def releases(prefixes)
    ArtifactFolder.open(FILES) do |path|
      built = Cutter::Recipes::Built.new("acme/invoice", Cutter::Folder.new(path))
      built.releases(prefixes).to_h { [it.tag.to_s, it.names] }
    end
  end
end
