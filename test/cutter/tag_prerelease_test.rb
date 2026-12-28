# frozen_string_literal: true

require "test_helper"
require "cutter/tag"

class TagPrereleaseTest < Minitest::Test
  BETA = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)

  def test_is_a_prerelease_for_a_version_with_a_prerelease_part
    assert_predicate Cutter::Tag.new("v2.0.0-beta.1", "", BETA), :prerelease?
  end

  def test_is_no_prerelease_for_a_version_without_one
    refute_predicate Cutter::Tag.new("v2.0.0", "", BETA), :prerelease?
  end

  def test_is_no_prerelease_for_a_name_that_is_no_version
    refute_predicate Cutter::Tag.new("v2.0.0-beta.1"), :prerelease?
  end
end
