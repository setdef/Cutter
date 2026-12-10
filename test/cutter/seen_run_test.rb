# frozen_string_literal: true

require "test_helper"
require "cutter/seen_run"

class SeenRunTest < Minitest::Test
  def self.seen(event: "push", status: "completed")
    Cutter::SeenRun.new(id: 5, event:, status:, url: "https://github.com/acme/invoice/actions/runs/5")
  end

  def test_counts_a_run_of_a_push_or_a_dispatch
    counted = %w[push workflow_dispatch pull_request schedule].map { SeenRunTest.seen(event: it).of_commit? }

    assert_equal [true, true, false, false], counted
  end

  def test_goes_until_github_says_it_completed
    going = %w[queued in_progress completed].map { SeenRunTest.seen(status: it).going? }

    assert_equal [true, true, false], going
  end

  def test_links_its_page
    assert_equal "run [5](https://github.com/acme/invoice/actions/runs/5)", SeenRunTest.seen.to_s
  end
end
