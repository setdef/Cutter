# frozen_string_literal: true

require "test_helper"
require "support/app_key"
require "support/build_cop_run"

class BuildCopAppExecutableTest < Minitest::Test
  REVERTED = "action=revert\ncommit=CULPRIT\nrun=2\n"
  REPORTED = "action=report\ncommit=CULPRIT\nrun=2\n"
  # What no run may write anywhere: the token on standard input, the token
  # and the key in the environment, the App's token, and a line of the App's
  # private key.
  SECRETS = [BuildCopKind::TOKEN, "from-environment", "key-from-environment", CannedApp::TOKEN,
             AppKey::PEM.lines.fetch(1).strip].freeze

  def test_pushes_the_revert_of_a_workflow_change_with_the_apps_token_once_the_runs_is_refused
    assert_equal [0, REVERTED, [CannedApp::TOKENS], "revert: feat: writes CSV"], BuildCopRun.with_app(true).result
  end

  def test_mints_the_apps_token_with_its_key_from_standard_input
    assert_equal [CannedApp::INSTALLATION, CannedApp::TOKENS], BuildCopRun.with_app(true).minted
  end

  def test_reports_a_workflow_change_that_the_runs_token_cant_push_without_an_app
    assert_equal [1, REPORTED, [], "feat: writes CSV"], BuildCopRun.of_workflow_change(true).result
  end

  def test_mints_no_token_for_a_revert_that_changes_no_workflow_file
    assert_empty BuildCopRun.with_app(true, BuildCopKind::CODE).minted
  end

  def test_mints_no_token_without_revert
    assert_empty BuildCopRun.with_app(false).minted
  end

  def test_never_writes_a_token_or_the_key_in_its_output_its_summary_or_gits_command_lines
    assert_empty BuildCopRun.with_app(true).written(SECRETS)
  end

  def test_masks_the_apps_token_on_standard_output
    assert_equal ["::add-mask::#{CannedApp::TOKEN}"], BuildCopRun.with_app(true).masks
  end

  def test_masks_nothing_when_it_mints_no_token
    assert_empty BuildCopRun.with_app(false).masks
  end

  def test_runs_git_where_the_secrets_could_have_shown
    pushed = / start .*credential\.helper=store --file=.* push --porcelain /

    assert_match pushed, BuildCopRun.with_app(true).trace, "git's trace shows no push with credentials"
  end
end
