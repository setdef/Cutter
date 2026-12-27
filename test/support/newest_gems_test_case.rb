# frozen_string_literal: true

require "stringio"
require "cutter/github/connection"
require "cutter/newest_gems"
require "support/github_stand_in"

class NewestGemsTestCase < Minitest::Test
  RELEASES = "GET /repos/acme/invoice/releases?per_page=100"
  RELEASE = lambda do |tag, *files|
    { "tag_name" => tag, "draft" => false, "prerelease" => false,
      "assets" => files.map { { "name" => it, "url" => "https://api.github.com/#{it}", "digest" => nil } } }
  end

  private

  def found
    GitHubStandIn.open do |stand_in|
      yield stand_in
      connection = Cutter::GitHub::Connection.new(stand_in.url, "", StringIO.new)
      Cutter::NewestGems.new(connection, "acme/invoice").to_a.map { [it.name, it.version.to_s, it.files] }
    end
  end
end
