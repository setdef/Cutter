# frozen_string_literal: true

require "test_helper"
require "json"
require "tmpdir"
require "cutter/npm/placeholder"
require "cutter/version_spelling"

class NpmPlaceholderTest < Minitest::Test
  FILES = Dir.mktmpdir do |folder|
    Cutter::Npm::Placeholder.new("@acme/invoice", "acme/invoice").write(folder)
    %w[package.json README.md].map { File.read(File.join(folder, it)) }
  end.freeze
  MANIFEST = JSON.parse(FILES.first).freeze

  def test_needs_a_version_of_itself_that_never_comes_so_that_nobody_can_install_it
    assert_equal({ "@acme/invoice" => Cutter::Npm::Placeholder::NEVER }, MANIFEST["dependencies"])
    refute_equal Cutter::Npm::Placeholder::NEVER, MANIFEST["version"]
  end

  def test_says_what_it_is
    said = "No version of @acme/invoice is out yet. This is a placeholder, and can't be installed."

    assert_equal said, MANIFEST["description"]
    assert_equal "# @acme/invoice\n\n#{said}\n\nIts source is at <https://github.com/acme/invoice>.\n", FILES.last
  end

  def test_gives_way_to_every_release
    assert_nil Cutter::VersionSpelling::SEMVER.read(MANIFEST["version"])
  end
end
