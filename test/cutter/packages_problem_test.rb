# frozen_string_literal: true

require "test_helper"
require "cutter/packages"

class PackagesProblemTest < Minitest::Test
  BAD_PREFIX = "is not letters, digits, and . _ - @, in parts between slashes that don't start with a period"

  def initialize(name)
    super
    @changelog = "CHANGELOG.md"
  end

  def test_reads_lines_of_a_prefix_and_a_changelog
    assert_nil problem("ferro-url/ gems/url/CHANGELOG.md\n\n  @acme/invoice@ CHANGELOG.md  \n")
  end

  def test_reads_no_line
    assert_nil problem("")
  end

  def test_stops_a_line_without_a_changelog
    assert_equal "the packages input's line ferro-url/ has no changelog path after its tag prefix",
                 problem("ferro-url/\n")
  end

  def test_stops_a_prefix_that_is_no_start_of_a_tags_name
    ["ferro?url/", "ferró/", "../", "a//b/", "/a/", ".a/"].each do |prefix|
      assert_equal "the packages input's tag prefix #{prefix} #{BAD_PREFIX}", problem("#{prefix} CHANGELOG.md"), prefix
    end
  end

  def test_stops_a_prefix_with_no_letter_or_digit_to_title_its_releases_with
    ["-/", "_/", "@/", "--/", "-/_/", "@-"].each do |prefix|
      assert_equal "the packages input's tag prefix #{prefix} has no letter or digit to title its releases with",
                   problem("#{prefix} CHANGELOG.md"), prefix
    end
  end

  def test_reads_a_prefix_with_a_letter_or_digit_among_other_characters
    assert_nil problem("-a/ CHANGELOG.md\n_9-/ a/CHANGELOG.md\n")
  end

  def test_stops_a_prefix_given_twice
    assert_equal "the packages input gives the tag prefix ferro-url/ twice",
                 problem("ferro-url/ gems/url/CHANGELOG.md\nferro-url/ CHANGELOG.md\n")
  end

  private

  def problem(text) = Cutter::Packages.read(text, @changelog).problem
end
