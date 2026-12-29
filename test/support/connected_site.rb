# frozen_string_literal: true

require "digest"
require "support/rubygems_stand_in"

class ConnectedSite < RubyGemsStandIn
  # A GitHub whose repository acme/invoice has a release with one gem, and a
  # RubyGems.org that has no gem of it, at one URL.
  REPOSITORY = "GET /repos/ACME/invoice"
  KEY = "POST /api/v1/api_key"
  PUSH = "POST /api/v1/gems"
  VERSIONS = "GET /api/v1/versions/invoice.json"
  TRUST = "POST /api/v1/gems/invoice/trusted_publishers"

  def fill
    release("invoice-0.1.0.gem" => "gem bytes")
    on(REPOSITORY, { "full_name" => "acme/invoice" })
    { VERSIONS => [404, "Not found."], KEY => [200, "rubygems_0a1b"], PUSH => [200, "Successfully registered gem"],
      TRUST.sub("POST", "GET") => [200, "[]"], TRUST => [201, "{}"] }.each { |line, answer| says(line, *answer) }
  end

  def release(files)
    # The release is on the second page of GitHub's list.
    list = "GET /repos/acme/invoice/releases?per_page=100"
    on(list, [{ "tag_name" => "v0.0.1", "draft" => true, "prerelease" => false, "assets" => [] }] * 100)
    on("#{list}&page=2",
       [{ "tag_name" => "v0.1.0", "draft" => false, "prerelease" => false, "assets" => files.map { asset(*it) } }])
  end

  def bodies(line) = requests.select { it.line == line }.map(&:body)

  def posts = requests.map(&:line).grep(/^POST/)

  private

  def asset(name, bytes)
    raw("GET /assets/#{name}", bytes)
    { "name" => name, "url" => "#{url}/assets/#{name}", "digest" => "sha256:#{Digest::SHA256.hexdigest(bytes)}" }
  end
end
