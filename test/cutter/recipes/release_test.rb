# frozen_string_literal: true

require "test_helper"
require "support/invoice_release"

class RecipesReleaseTest < Minitest::Test
  def test_refuses_a_file_that_github_gives_no_digest_of
    file = Cutter::GitHub::ReleaseFile.new("invoice.zip", "invoice.zip", nil)
    release = Cutter::Recipes::Release.new("acme/invoice", "v1.3.0", [file])

    assert_equal "GitHub gives no SHA-256 of invoice.zip",
                 assert_raises(Cutter::Unpublishable) { release.digest("invoice.zip") }.message
  end

  def test_renames_a_file_by_the_whole_version_alone
    names = { "a-1.2.0.zip" => "a-1.3.0.zip", "a-11.2.0.zip" => "a-11.2.0.zip", "a-1.2.01.zip" => "a-1.2.01.zip" }

    before = Cutter::Version.parse("1.2.0")

    assert_equal(names, names.to_h { |name, _| [name, InvoiceRelease.of("v1.3.0").renamed(name, before)] })
  end
end
