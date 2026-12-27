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

    assert_equal [[], %w[gem linux]], [GEM.push(FILES, registry), registry.pushed]
  end

  def test_counts_a_file_that_rubygems_has_as_pushed
    assert_empty GEM.push(FILES, FakeRegistry.new(%i[taken pushed]))
  end

  def test_gives_the_problem_of_each_file_it_couldnt_push
    assert_equal ["No."], GEM.push(FILES, FakeRegistry.new(["No."]))
  end

  def test_leaves_out_the_files_that_rubygems_has
    assert_equal ["invoice-0.1.0-x86_64-linux.gem"], GEM.without(["invoice-0.1.0.gem"]).files
  end
end
