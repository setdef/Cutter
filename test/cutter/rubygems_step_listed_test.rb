# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "cutter/rubygems/refusal"
require "support/rubygems_step_test_case"

class RubyGemsStepListedTest < RubyGemsStepTestCase
  PLATFORMS = GEM.merge("invoice-1.2.0-java.gem" => "java bytes",
                        "invoice-1.2.0-x86_64-linux.gem" => "linux bytes").freeze

  def test_pushes_only_the_files_that_rubygems_lacks
    lists("invoice-1.2.0-x86_64-linux.gem")

    assert_equal ["java bytes", "gem bytes"], push(PLATFORMS)
  end

  def test_says_which_files_rubygems_has_already
    lists("invoice-1.2.0-x86_64-linux.gem")
    push(PLATFORMS)

    assert_includes summary, "RubyGems.org has the version of invoice-1.2.0-x86_64-linux.gem already, " \
                             "so Cutter published nothing of it\n"
  end

  def test_closes_the_issue_of_a_release_whose_every_file_rubygems_lists
    lists("invoice-1.2.0.gem")

    assert_equal [[], [[], ["rubygems releases", "rubygems v1.2.0"]]], [push(GEM), desk.settled]
  end

  def test_asks_once_for_each_gems_name
    push(PLATFORMS.merge("invoice-cli-1.2.0.gem" => "cli bytes"))

    assert_equal %w[invoice invoice-cli], catalog.asked.sort
  end

  def test_asks_nothing_for_a_file_that_is_named_for_no_gem_of_the_release
    push({ "invoice.gem" => "gem bytes" })

    assert_empty catalog.asked
  end

  def test_pushes_every_file_when_rubygems_refuses_to_list_them
    lists_with(Cutter::RubyGems::Refusal.new("Down."))

    assert_equal ["java bytes", "linux bytes", "gem bytes"], push(PLATFORMS)
  end

  def test_pushes_every_file_when_no_answer_comes_for_the_list
    lists_with(Cutter::GitHub::Unanswered.new("No answer."))

    assert_equal ["java bytes", "linux bytes", "gem bytes"], push(PLATFORMS)
  end

  private

  def lists(*names) = lists_with(names)

  def lists_with(answer)
    self.catalog = FakeCatalog.new({ "invoice" => answer })
  end

  def push(files)
    registry = FakeRegistry.new
    run_step({ "v1.2.0" => files }, registry)
    registry.pushed
  end
end
