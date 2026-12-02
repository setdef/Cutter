# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"

class PackageTagTest < Minitest::Test
  def test_has_the_version_of_a_tag_named_its_prefix_v_and_a_version
    tag = Cutter::PackageTag.new("ferro-url/v0.3.0", "ferro-url/")

    assert_nil tag.problem
    assert_equal "0.3.0", tag.version.to_s
    assert_equal "ferro-url/v0.3.0", tag.to_s
  end

  def test_stops_a_tag_of_another_prefix
    tag = Cutter::PackageTag.new("ferro-time/v0.3.0", "ferro-url/")

    assert_nil tag.version
    assert_equal "ferro-time/v0.3.0 is not ferro-url/v plus a version such as ferro-url/v0.4.0", tag.problem
  end

  def test_stops_a_tag_of_its_prefix_without_a_version
    assert_nil Cutter::PackageTag.new("ferro-url/v0.3", "ferro-url/").version
    assert_nil Cutter::PackageTag.new("ferro-url/v0.3.0-rc.1", "ferro-url/").version
  end

  def test_reads_its_prefix_as_it_is_written
    # A dot in the prefix is a dot, not any character.
    assert_nil Cutter::PackageTag.new("a-b/v1.0.0", "a.b/").version
  end

  def test_takes_no_project_tag_as_its_own
    assert_nil Cutter::PackageTag.new("v0.3.0", "ferro-url/").version
  end
end
