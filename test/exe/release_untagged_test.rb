# frozen_string_literal: true

require "test_helper"
require "support/untagged_execution"

class ReleaseUntaggedExecutableTest < Minitest::Test
  RUNS_TOKEN = "Bearer #{UntaggedExecution::TOKEN}".freeze
  APPS_TOKEN = "Bearer #{CannedApp::TOKEN}".freeze
  # What no run may write anywhere: the token on standard input, the token
  # and the key in the environment, the App's token, and a line of the App's
  # private key.
  SECRETS = [UntaggedExecution::TOKEN, "from-environment", "key-from-environment", CannedApp::TOKEN,
             AppKey::PEM.lines.fetch(1).strip].freeze

  def test_releases_the_commit_with_no_tag_pushed
    assert_predicate UntaggedExecution.of(UntaggedExecution::SAME), :released?
  end

  def test_makes_the_tag_object_and_its_reference_with_the_runs_token_where_the_workflow_files_are_the_same
    assert_equal [[RUNS_TOKEN], [RUNS_TOKEN]], UntaggedExecution.of(UntaggedExecution::SAME).tag_tokens
  end

  def test_mints_no_token_where_the_workflow_files_are_the_same
    assert_empty UntaggedExecution.of(UntaggedExecution::SAME).masks
  end

  def test_makes_the_reference_with_the_apps_token_only_once_github_refused_it_to_the_runs
    assert_equal [[RUNS_TOKEN, RUNS_TOKEN], [RUNS_TOKEN, APPS_TOKEN]], UntaggedExecution.of(UntaggedExecution::OTHER).tag_tokens
  end

  def test_masks_the_apps_token_on_standard_output
    assert_equal ["::add-mask::#{CannedApp::TOKEN}"], UntaggedExecution.of(UntaggedExecution::OTHER).masks
  end

  def test_never_writes_a_token_or_the_key_in_its_output_its_summary_or_its_outputs
    shown = UntaggedExecution.of(UntaggedExecution::OTHER).shown

    assert_empty(SECRETS.select { shown.include?(it) })
  end
end
