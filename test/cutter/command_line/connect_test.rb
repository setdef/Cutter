# frozen_string_literal: true

require "test_helper"
require "support/connect_test_case"

class ConnectTest < ConnectTestCase
  PLAN = "cutter connect canned will, for acme/invoice:\n  @acme/invoice  trust the workflow\nYou aren't logged in.\n"

  def test_shows_the_plan_then_what_it_did_and_what_to_do_next
    assert_equal [0, "#{PLAN}@acme/invoice: trusted now\n\nRelease a version by Monday.\n", ""], connect("canned")
  end

  def test_opens_the_channel_for_the_tasks_and_closes_it_after_them
    connect("canned")

    assert_equal %w[open @acme/invoice close], channel.log
  end

  def test_gives_the_channel_the_packages_after_its_name
    connect("canned", "@acme/invoice", "@acme/receipt")

    assert_equal %w[@acme/invoice @acme/receipt], channel.asked.first
  end

  def test_goes_on_after_a_package_with_a_problem_and_fails
    channel({ "a" => "npm answered 403", "b" => nil })
    status, out, = connect("canned")

    assert_equal [1, ["a: npm answered 403", "b: trusted now", "", "Run it again."]],
                 [status, out.lines(chomp: true).last(4)]
  end

  def test_escapes_what_a_terminal_would_act_on_in_a_channels_words
    channel({ "a" => "npm said \e[2J" })

    assert_includes connect("canned")[1], 'a: npm said \e[2J'
  end

  def test_shows_the_plan_alone_with_dry_run
    assert_equal [[0, "#{PLAN}\nNext, run cutter connect canned without --dry-run.\n", ""], []],
                 [connect("canned", "--dry-run"), channel.log]
  end

  def test_leaves_out_what_to_do_next_with_quiet
    assert_equal "#{PLAN}@acme/invoice: trusted now\n", connect("canned", "-q")[1]
  end

  def test_opens_no_channel_with_nothing_to_do
    channel({})

    assert_equal [0, []], [connect("canned").first, channel.log]
  end

  def test_needs_a_channel_it_knows
    assert_equal [[2, "", "cutter: connect needs a channel after it: canned\n"],
                  [2, "", "cutter: unknown channel caned; did you mean canned?\n"]], [connect, connect("caned")]
  end
end
