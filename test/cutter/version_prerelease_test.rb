# frozen_string_literal: true

require "test_helper"
require "cutter/version"

class VersionPrereleaseTest < Minitest::Test
  def test_reads_and_writes_a_prerelease_part
    texts = %w[1.2.0-alpha.1 4.1.0-1 4.1.0-dev-10 1.0.0-x-y-z.--]

    assert_equal(texts, texts.map { Cutter::Version.parse(it).to_s })
  end

  def test_orders_by_semantic_versionings_precedence
    # Semantic Versioning 2.0.0's own example, in section 11.
    assert_sorted %w[1.0.0-alpha 1.0.0-alpha.1 1.0.0-alpha.beta 1.0.0-beta 1.0.0-beta.2 1.0.0-beta.11 1.0.0-rc.1
                     1.0.0]
  end

  def test_ranks_an_identifier_of_digits_below_one_with_a_letter_or_a_hyphen
    assert_sorted %w[4.1.0-1 4.1.0-99 4.1.0-- 4.1.0-preview2]
  end

  def test_compares_an_identifier_with_a_letter_as_ascii_text
    assert_sorted %w[4.1.0-Z 4.1.0-a 4.1.0-dev-10 4.1.0-dev-9]
  end

  def test_orders_the_three_numbers_before_the_prerelease_part
    assert_sorted %w[0.9.9-rc.1 1.0.0-alpha 1.0.0 1.0.1-alpha]
  end

  def test_is_equal_only_with_the_same_prerelease_part
    candidate = Cutter::Version.parse("1.0.0-rc.1")
    others = [Cutter::Version.new(1, 0, 0, Cutter::Prerelease.read("rc.1")), Cutter::Version.parse("1.0.0-rc.2"),
              Cutter::Version::STABLE]

    assert_equal([true, false, false], others.map { it == candidate })
  end

  def test_is_no_stable_version_with_a_prerelease_part
    assert_equal([false, false, true], %w[1.2.0-alpha.1 1.0.0-rc.1 1.2.0].map { Cutter::Version.parse(it).stable? })
  end

  def test_names_no_release_branch_for_a_patch_with_a_prerelease_part
    assert_equal([nil, "release/1.0"], %w[1.0.1-rc.1 1.0.1].map { Cutter::Version.parse(it).release_branch })
  end

  def test_has_a_prerelease_part_or_none
    assert_equal([true, true, false], %w[1.2.0-alpha.1 0.4.0-rc.1 1.2.0].map { Cutter::Version.parse(it).prerelease? })
  end

  private

  def assert_sorted(texts) = assert_equal(texts, texts.reverse.map { Cutter::Version.parse(it) }.sort.map(&:to_s))
end
