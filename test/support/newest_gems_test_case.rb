# frozen_string_literal: true

require "cutter/newest_gems"
require "cutter/package"
require "cutter/sole_project"

class NewestGemsTestCase < Minitest::Test
  RELEASE = lambda do |tag, *files|
    { "tag_name" => tag, "draft" => false, "prerelease" => false,
      "assets" => files.map { { "name" => it, "url" => "https://api.github.com/#{it}", "digest" => nil } } }
  end
  SOLE = Cutter::SoleProject.new("CHANGELOG.md").to_a.freeze
  PACKAGES = %w[invoice/ receipt/].map { Cutter::Package.new(it, "#{it}CHANGELOG.md") }.freeze

  private

  def newest(projects, *releases)
    Cutter::NewestGems.new(releases, projects).to_a.map { [it.name, it.version.to_s, it.files] }
  end
end
