# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"
require "cutter/recipes/repositories"
require "support/client_test_case"

class RepositoriesTest < ClientTestCase
  def test_checks_out_the_default_branch_in_a_folder_that_it_makes
    stand_in.on("GET /repos/acme/homebrew-tap", { "default_branch" => "main" })
    Dir.mktmpdir do |root|
      checkout = repositories.checkout("acme/homebrew-tap", File.join(root, "acme", "tap"))

      assert_equal ["main", ["acme/tap"]], [checkout.branch, Dir.glob("*/*", base: root)]
    end
  end

  def test_gives_what_github_says_of_the_project
    stand_in.on("GET /repos/acme/invoice", { "description" => "Sends  invoices " })

    assert_equal "Sends invoices", repositories.project("acme/invoice").description
  end

  def test_refuses_a_repository_that_github_doesnt_show
    refusal = assert_raises(Cutter::Unpublishable) { repositories.project("acme/invoice") }

    assert_equal "GitHub shows this job no repository acme/invoice; it has to be there, and public", refusal.message
  end

  private

  def repositories = Cutter::Recipes::Repositories.new(connection, "https://github.com", log)
end
