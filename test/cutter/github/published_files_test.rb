# frozen_string_literal: true

require "test_helper"
require "cutter/github/published_files"
require "support/client_test_case"

class GitHubPublishedFilesTest < ClientTestCase
  ASSET = { "name" => "invoice-1.2.0.gem", "url" => "ASSET_URL", "digest" => "sha256:00" }.freeze

  def test_lists_the_files_of_the_published_release_of_a_tag
    stand_in.on("GET #{REPO}/releases/tags/invoice/v1.2.0", { "assets" => [ASSET] })

    assert_equal([ASSET.values], files.of("invoice/v1.2.0").map { [it.name, it.url, it.digest] })
  end

  def test_gives_when_github_published_a_release_in_the_one_request_for_its_files
    stand_in.on("GET #{REPO}/releases/tags/v1.2.0", { "assets" => [], "published_at" => "2027-01-01T12:00:00Z" })
    published = files
    published.of("v1.2.0")

    assert_equal [Time.utc(2027, 1, 1, 12), 1], [published.published_at("v1.2.0"), stand_in.requests.size]
  end

  def test_lists_nothing_for_a_tag_with_no_published_release
    assert_nil files.of("v1.2.0")
  end

  private

  def files = Cutter::GitHub::PublishedFiles.new(connection, "acme/invoice")
end
