# frozen_string_literal: true

require "test_helper"
require "cutter/tag"
require "cutter/tag_form"

class TagFormPrereleaseTest < Minitest::Test
  def initialize(name)
    super
    # How a project would name tags whose versions may have a prerelease part.
    @form = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)
  end

  def test_reads_a_tag_with_a_prerelease_part_or_none
    names = %w[v1.2.0-alpha.1 v4.1.0-dev-10 v1.0.0-0.3.7 v1.0.0-x.7.z.92 v1.2.0]

    assert_equal(%w[1.2.0-alpha.1 4.1.0-dev-10 1.0.0-0.3.7 1.0.0-x.7.z.92 1.2.0],
                 names.map { Cutter::Tag.new(it, "", @form).version.to_s })
  end

  def test_reads_no_prerelease_part_that_semantic_versioning_forbids
    names = ["v1.2.0-01", "v1.2.0-", "v1.2.0-a..b", "v1.2.0-a.", "v1.2.0-a_b", "v1.2.0-a+b", "v1.2.0-a\nv1.2.0"]

    assert_equal([nil] * names.size, names.map { Cutter::Tag.new(it, "", @form).version })
  end

  def test_reads_no_prerelease_part_by_the_form_of_three_numbers
    assert_nil Cutter::Tag.new("v1.2.0-alpha.1", "", Cutter::TagForm.new).version
  end
end
