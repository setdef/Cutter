# frozen_string_literal: true

require "test_helper"
require "support/helper_home"
require "support/hooked_checkout"

class GitIsolationTest < Minitest::Test
  def test_runs_no_credential_helper_of_a_home_folder
    HelperHome.open do |home|
      _, error = home.ask

      refute_predicate home, :helper_ran?
      assert_match(%r{could not read Username for 'https://localhost'}, error)
    end
  end

  def test_would_run_the_helper_of_a_home_folder_without_the_isolation
    HelperHome.open do |home|
      answer, = home.ask("GIT_CONFIG_GLOBAL" => nil)

      assert_predicate home, :helper_ran?
      assert_match(/^username=helper$/, answer)
    end
  end

  def test_reads_no_setting_of_a_home_folder_through_cutter_git
    HelperHome.open do |home|
      refute_match(/credential\.helper/, home.settings)
    end
  end

  def test_restores_the_variables_afterward
    before = GitIsolation.values
    GitIsolation.within { nil }

    assert_equal before, ENV.values_at(*GitIsolation::NAMES)
  end

  def test_leaves_the_repository_of_a_hook_as_it_was
    HookedCheckout.open { |checkout| assert_commit_keeps_state(checkout) }
  end

  def test_leaves_the_repository_of_a_hook_in_a_linked_worktree_as_it_was
    HookedCheckout.open { |checkout| assert_commit_keeps_state(checkout.linked_worktree) }
  end

  private

  def assert_commit_keeps_state(checkout)
    output, status = checkout.commit

    assert_equal HookedCheckout::UNTOUCHED, checkout.state, output
    assert_predicate status, :success?, output
  end
end
