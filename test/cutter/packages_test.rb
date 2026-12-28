# frozen_string_literal: true

require "test_helper"
require "cutter/package_line"
require "cutter/packages"

class PackagesTest < Minitest::Test
  FERRO = %w[ferro-url/ ferro-time/].freeze

  def test_gives_each_package_its_changelog
    assert_equal %w[ferro-url/CHANGELOG.md ferro-time/CHANGELOG.md], packages(FERRO).to_a.map(&:changelog)
  end

  def test_gives_a_tag_to_the_package_whose_prefix_it_starts_with
    package = packages(FERRO).of_tag("ferro-time/v0.5.0")

    assert_equal ["ferro-time/CHANGELOG.md", "0.5.0"],
                 [package.changelog, package.tag("ferro-time/v0.5.0").version.to_s]
  end

  def test_gives_a_tag_to_the_package_of_the_longest_prefix_it_starts_with
    nested = packages(%w[a/ a/b/])

    assert_equal(%w[a/b/CHANGELOG.md a/CHANGELOG.md], %w[a/b/v1.0.0 a/v1.0.0].map { nested.of_tag(it).changelog })
  end

  def test_stops_a_tag_of_no_packages_prefix
    tag = packages(FERRO).of_tag("v0.4.0").tag("v0.4.0")

    assert_equal [nil, "v0.4.0 starts with no package's tag prefix: ferro-url/ or ferro-time/"],
                 [tag.version, tag.problem]
  end

  def test_stops_a_tag_that_has_a_prefix_after_its_start
    tag = packages(FERRO).of_tag("x/ferro-url/v0.3.0").tag("x/ferro-url/v0.3.0")

    assert_equal "x/ferro-url/v0.3.0 starts with no package's tag prefix: ferro-url/ or ferro-time/", tag.problem
  end

  private

  def packages(prefixes)
    Cutter::Packages.new(prefixes.map { Cutter::PackageLine.new(it, "#{it}CHANGELOG.md") }, "CHANGELOG.md")
  end
end
