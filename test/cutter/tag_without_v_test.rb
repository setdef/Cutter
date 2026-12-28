# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"
require "cutter/tag"
require "cutter/tag_form"

class TagWithoutVTest < Minitest::Test
  def initialize(name)
    super
    @form = Cutter::TagForm.new(mark: "")
  end

  def test_reads_the_version_of_a_tag_without_the_v
    tags = [Cutter::Tag.new("0.4.0", "", @form), Cutter::PackageTag.new("invoice/1.2.3", "invoice/", @form)]

    assert_equal(%w[0.4.0 1.2.3], tags.map { it.version.to_s })
  end

  def test_says_a_tag_is_no_version
    assert_equal "0.4 is not a version such as 0.4.0", Cutter::Tag.new("0.4", "", @form).problem
  end

  def test_says_a_packages_tag_is_no_version_after_its_prefix
    assert_equal "invoice/0.4 is not invoice/ plus a version such as invoice/0.4.0",
                 Cutter::PackageTag.new("invoice/0.4", "invoice/", @form).problem
  end

  def test_names_both_versions_as_the_packages_tags
    assert_equal "CHANGELOG.md calls for invoice/0.4.0, not invoice/0.3.3",
                 Cutter::PackageTag.new("invoice/0.3.3", "invoice/", @form).uncalled("CHANGELOG.md", "0.4.0")
  end
end
