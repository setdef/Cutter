# frozen_string_literal: true

require "test_helper"
require "support/stable_record_run"

class RecordStableExeTest < Minitest::Test
  # What no run may write anywhere: the token on standard input, the token
  # and the key in the environment, the App's token, and a line of the App's
  # private key.
  SECRETS = [StableRecordKind::TOKEN, "from-environment", "key-from-environment", CannedApp::TOKEN,
             AppKey::PEM.lines.fetch(1).strip].freeze

  def test_moves_stable_with_the_runs_token_when_the_workflow_files_are_the_same
    assert_equal [0, ["Bearer #{StableRecordKind::TOKEN}"]], StableRecordRun.of(app: true, differing: false).moved
  end

  def test_mints_no_token_when_the_workflow_files_are_the_same
    assert_empty StableRecordRun.of(app: true, differing: false).masks
  end

  def test_moves_stable_with_the_apps_token_once_github_refused_the_move_to_the_runs
    assert_equal [0, ["Bearer #{StableRecordKind::TOKEN}", "Bearer #{CannedApp::TOKEN}"]],
                 StableRecordRun.of(app: true, differing: true).moved
  end

  def test_mints_the_apps_token_with_its_key_from_standard_input
    assert_includes StableRecordRun.of(app: true, differing: true).lines, CannedApp::TOKENS
  end

  def test_masks_the_apps_token_on_standard_output
    assert_equal ["::add-mask::#{CannedApp::TOKEN}"], StableRecordRun.of(app: true, differing: true).masks
  end

  def test_never_writes_a_token_or_the_key_in_its_output_or_its_summary
    shown = StableRecordRun.of(app: true, differing: true).shown

    assert_empty(SECRETS.select { shown.include?(it) })
  end

  def test_leaves_stable_without_an_app_when_the_workflow_files_differ
    assert_equal [0, ["Bearer #{StableRecordKind::TOKEN}"]], StableRecordRun.of(app: false, differing: true).moved
  end

  def test_warns_that_stable_stays_without_an_app
    warnings = StableRecordRun.of(app: false, differing: true).warnings.map { it[/\A::warning::[^:]*/] }

    assert_equal ["::warning::stable stays at 3a1b2c0"], warnings
  end

  def test_says_it_moved_stable
    assert_includes StableRecordRun.of(app: true, differing: true).summary,
                    "Moved stable from 3a1b2c0 to 4f2a9c1, the commit of v1.0.0, with the GitHub App's token"
  end
end
