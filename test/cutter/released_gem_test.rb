# frozen_string_literal: true

require "test_helper"
require "cutter/github/release_file"
require "cutter/released_gem"
require "cutter/version"
require "support/fake_registry"
require "support/fake_release_files"

class ReleasedGemTest < Minitest::Test
  BYTES = { "invoice-0.1.0.gem" => "gem", "invoice-0.1.0-x86_64-linux.gem" => "linux" }.freeze
  FILES = FakeReleaseFiles.new({ "v0.1.0" => BYTES })
  GEM = Cutter::ReleasedGem.new("invoice", Cutter::Version.parse("0.1.0"), FILES.of("v0.1.0"))

  def test_pushes_the_file_of_each_platform
    registry = FakeRegistry.new

    assert_equal [[], %w[linux gem]], [GEM.push(FILES, registry), registry.pushed]
  end

  def test_counts_a_file_that_rubygems_has_as_pushed
    assert_empty GEM.push(FILES, FakeRegistry.new(%i[taken pushed]))
  end

  def test_gives_the_problem_of_each_file_it_couldnt_push
    assert_equal ["No."], GEM.push(FILES, FakeRegistry.new([:pushed, "No."]))
  end

  def test_pushes_the_gem_for_every_platform_after_the_others
    registry = FakeRegistry.new
    GEM.push(FILES, registry)

    assert_equal %w[linux gem], registry.pushed
  end

  def test_holds_the_gem_for_every_platform_back_while_another_is_missing
    registry = FakeRegistry.new(["No."])

    assert_equal [["No.", "Cutter didn't push invoice-0.1.0.gem, which RubyGems would install on a computer whose " \
                          "platform's gem is missing. It goes up once RubyGems.org has " \
                          "invoice-0.1.0-x86_64-linux.gem."], ["linux"]], [GEM.push(FILES, registry), registry.pushed]
  end

  def test_names_each_gem_that_the_one_for_every_platform_waits_for
    bytes = BYTES.merge("invoice-0.1.0-arm64-darwin.gem" => "mac", "invoice-0.1.0-java.gem" => "java")
    files = FakeReleaseFiles.new({ "v0.1.0" => bytes })
    problems = Cutter::ReleasedGem.new("invoice", GEM.version, files.of("v0.1.0"))
                                  .push(files, FakeRegistry.new(%w[No. No. No.]))

    assert_includes problems.last, "has invoice-0.1.0-x86_64-linux.gem, invoice-0.1.0-arm64-darwin.gem, and " \
                                   "invoice-0.1.0-java.gem."
  end

  def test_leaves_out_the_files_that_rubygems_has
    assert_equal ["invoice-0.1.0-x86_64-linux.gem"], GEM.without(["invoice-0.1.0.gem"]).files
  end

  def test_keeps_a_file_named_for_another_version_whatever_rubygems_has
    files = FakeReleaseFiles.new({ "v0.1.0" => { "invoice-0.0.9-java.gem" => "java" } })
    gem = Cutter::ReleasedGem.new("invoice", GEM.version, files.of("v0.1.0"))

    assert_equal ["invoice-0.0.9-java.gem"], gem.without(["invoice-0.0.9-java.gem"]).files
  end
end
