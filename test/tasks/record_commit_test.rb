# frozen_string_literal: true

require "test_helper"
require "tasks/record_commit"

class RecordCommitTest < Minitest::Test
  BOT = "github-actions[bot]"
  EMAIL = "41898282+github-actions[bot]@users.noreply.github.com"

  def test_reads_the_version_from_the_bots_record_of_a_release
    assert_equal "0.4.6", RecordCommit.new(BOT, EMAIL, "chore: record v0.4.6 in the changelog").version
  end

  def test_reads_the_version_from_the_record_of_a_packages_release
    assert_equal "1.2.0", RecordCommit.new(BOT, EMAIL, "chore: record invoice/v1.2.0 in the changelog").version
  end

  def test_reads_the_version_from_the_bots_commit_of_a_release
    assert_equal "0.4.6", RecordCommit.new(BOT, EMAIL, "chore: release v0.4.6").version
  end

  def test_has_no_version_for_the_release_of_several_packages
    assert_nil RecordCommit.new(BOT, EMAIL, "chore: release invoice/v1.2.0, receipt/v0.3.0").version
  end

  def test_has_no_version_when_a_person_wrote_the_message
    assert_nil RecordCommit.new("Kerrick Long", EMAIL, "chore: record v0.4.6 in the changelog").version
  end

  def test_has_no_version_when_a_person_committed_under_the_bots_name
    assert_nil RecordCommit.new(BOT, "kerrick@example.test", "chore: record v0.4.6 in the changelog").version
  end

  def test_has_no_version_when_the_bot_wrote_another_message
    assert_nil RecordCommit.new(BOT, EMAIL, "chore: bump the pins to v0.4.6").version
  end

  def test_has_no_version_for_a_subject_that_only_contains_a_record
    assert_nil RecordCommit.new(BOT, EMAIL, "fix: chore: record v0.4.6 in the changelog").version
  end

  def test_has_no_version_for_a_message_that_only_starts_like_a_record
    assert_nil RecordCommit.new(BOT, EMAIL, "chore: record v0.4.6 in the changelog and more").version
  end
end
