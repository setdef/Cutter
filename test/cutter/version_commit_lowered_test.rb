# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitLoweredTest < VersionCommitTestCase
  # The commits on trunk between the release before, v0.3.2, and the run's: one
  # whose change called for 0.5.0, Cutter's version commit for it, and one
  # that takes the change back.
  BREAKING = "b" * 40
  WROTE = "c" * 40
  REVERT = "d" * 40
  SUBJECT = "chore: write v0.5.0 into the version files"
  LOWERED = "chore: write v0.4.0 into the version files"

  def test_lowers_the_version_that_it_wrote_for_a_change_that_is_gone
    stating(GEM => %w[0.5.0 0.3.2])
    run_untagged

    assert_equal [[LOWERED, version("0.4.0")]], written
  end

  def test_leaves_a_version_that_a_person_wrote_before_the_version_commit
    stating(GEM => %w[0.5.0 0.5.0])
    run_untagged

    assert_empty written
  end

  def test_leaves_a_version_that_a_person_raised_past_the_one_it_wrote
    stating(GEM => %w[0.6.0 0.3.2])
    run_untagged

    assert_empty written
  end

  def test_goes_by_the_newest_version_commit
    stating({ GEM => %w[0.5.0 0.3.2] }, REVERT => LOWERED)
    run_untagged

    assert_empty written
  end

  def test_lowers_a_file_that_the_version_commit_added_the_version_to
    stating(GEM => ["0.5.0", nil])
    run_untagged

    assert_equal [LOWERED], written.map(&:first)
  end

  private

  def stating(files, messages = {})
    # What each file states at the run's commit, and before the version commit.
    texts = files.transform_values { |now, before| [version(now), before && version(before)] }
    trunk(texts.flat_map { |path, (now, before)| [[[path, SHA], now], [[path, BREAKING], before]] }.to_h.compact,
          SETTINGS, messages)
    tip(texts.transform_values(&:first))
  end

  def trunk(files, settings, messages = {})
    held(trunk: [InvoiceRepository::RELEASED, BREAKING, WROTE, REVERT, SHA],
         files: HELD.fetch(:files).merge([".config/cutter.yml", SHA] => settings, **files),
         messages: { WROTE => SUBJECT, **messages })
  end
end
