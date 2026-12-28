# frozen_string_literal: true

require "test_helper"
require "cutter/tag"
require "cutter/tag_form"

class TagFormPrereleaseTest < Minitest::Test
  def self.version(name, form = Cutter::PrereleaseForm.new) = Cutter::Tag.new(name, "", form).version

  def test_reads_the_betas_that_cutter_makes_and_versions_without_one
    names = %w[v2.0.0-beta.1 v2.0.0-beta.10 v1.2.0]

    assert_equal(%w[2.0.0-beta.1 2.0.0-beta.10 1.2.0], names.map { TagFormPrereleaseTest.version(it).to_s })
  end

  def test_reads_no_other_prerelease_part
    names = ["v1.2.0-alpha.1", "v2.0.0-beta", "v2.0.0-beta.01", "v2.0.0-beta.1+b", "v2.0.0-beta.1\nv1.2.0"]

    assert_equal([nil] * names.size, names.map { TagFormPrereleaseTest.version(it) })
  end

  def test_reads_none_by_the_form_of_three_numbers
    assert_nil TagFormPrereleaseTest.version("v2.0.0-beta.1", Cutter::TagForm.new)
  end
end
