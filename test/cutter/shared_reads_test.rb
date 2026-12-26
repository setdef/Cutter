# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"
require "support/fake_github"

class SharedReadsTest < Minitest::Test
  README = { "path" => "README.md", "before" => 'tag: "v', "after" => '"' }.freeze
  NO_RELEASE = Data.define(:commit, :previous).new("4f2a9c1", nil)
  PACKAGES = %w[invoice/ receipt/].map { { "prefix" => it, "changelog" => "a.md", "version-files" => [README] } }.freeze

  def test_reads_a_file_once_for_every_package_that_declares_it
    github = FakeGitHub.new
    settings = Cutter::FileSettings.new("packages" => PACKAGES)
    settings.packages.to_a.each { it.files_at(github, NO_RELEASE, Cutter::TargetVersions.new(nil)).versions }

    assert_equal [:file], github.requests
  end
end
