# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"

class BranchNamesTest < Minitest::Test
  def test_reads_each_name_from_its_key
    assert_equal %w[main production], names("trunk" => "main", "stable" => "production")
  end

  def test_takes_the_default_of_a_key_the_file_leaves_out
    assert_equal [%w[trunk stable], %w[main stable], %w[trunk production]],
                 [names, names("trunk" => "main"), names("stable" => "production")]
  end

  def test_hands_the_names_to_the_projects_tags
    assert_equal "main",
                 Cutter::FileSettings.new({ "trunk" => "main" }).packages.to_a.first.tag("v1.0.0").branches.trunk
  end

  private

  def names(values = {}) = Cutter::FileSettings.new(values).branches.then { [it.trunk, it.stable] }
end
