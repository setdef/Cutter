# frozen_string_literal: true

require "test_helper"
require "cutter/packages"

class PackagesTest < Minitest::Test
  FERRO = <<~TEXT
    ferro-url/ gems/url/CHANGELOG.md
    ferro-time/  gems/time/CHANGELOG.md

  TEXT

  def initialize(name)
    super
    @changelog = "CHANGELOG.md"
  end

  def test_reads_one_project_when_no_package_is_given
    assert_equal ["CHANGELOG.md"], changelogs("")
    assert_equal "0.4.0", version_of("v0.4.0", "")
  end

  def test_reads_a_package_from_each_line
    assert_equal %w[gems/url/CHANGELOG.md gems/time/CHANGELOG.md], changelogs(FERRO)
  end

  def test_takes_a_changelog_path_with_a_space
    assert_equal ["gems/url/Change Log.md"], changelogs("ferro-url/ gems/url/Change Log.md\n")
  end

  def test_gives_a_tag_to_the_package_whose_prefix_it_starts_with
    assert_equal ["gems/time/CHANGELOG.md", "0.5.0"],
                 [package_of("ferro-time/v0.5.0", FERRO).changelog, version_of("ferro-time/v0.5.0", FERRO)]
  end

  def test_gives_a_tag_to_the_package_of_the_longest_prefix_it_starts_with
    nested = "a/ a/CHANGELOG.md\na/b/ a/b/CHANGELOG.md\n"

    assert_equal(%w[a/b/CHANGELOG.md a/CHANGELOG.md], %w[a/b/v1.0.0 a/v1.0.0].map { package_of(it, nested).changelog })
  end

  def test_stops_a_tag_of_no_packages_prefix
    tag = package_of("v0.4.0", FERRO).tag("v0.4.0")

    assert_equal [nil, "v0.4.0 starts with no package's tag prefix: ferro-url/ or ferro-time/"],
                 [tag.version, tag.problem]
  end

  def test_stops_a_tag_that_has_a_prefix_after_its_start
    tag = package_of("x/ferro-url/v0.3.0", FERRO).tag("x/ferro-url/v0.3.0")

    assert_equal "x/ferro-url/v0.3.0 starts with no package's tag prefix: ferro-url/ or ferro-time/", tag.problem
  end

  private

  def changelogs(text) = Cutter::Packages.read(text, @changelog).to_a.map(&:changelog)

  def package_of(name, text) = Cutter::Packages.read(text, @changelog).of_tag(name)

  def version_of(name, text) = package_of(name, text).tag(name).version.to_s
end
