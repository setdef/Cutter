# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountNextsTest < NpmChannelTestCase
  # A version that came from the publisher of LISTED.
  FROM_OURS = { "_npmUser" => { "trustedPublisher" => { "oidcConfigId" => "u1" } } }.freeze

  def test_says_by_when_to_release_after_it_set_a_package_up
    npm_has("invoice" => nil)
    built({ name: "invoice" })
    day = (Time.now + (2 * 24 * 60 * 60)).strftime("%Y-%m-%d")

    assert_includes carried("invoice").closing.done.first, "Next, release a version by #{day} "
  end

  def test_gives_no_date_when_npm_trusted_the_workflow_before
    npm_has("invoice" => "1.0.0")
    npm_says("trust list" => [LISTED])
    stand_in.on("GET /invoice?write=true", { "versions" => { "1.0.0" => FROM_OURS } })

    assert_equal Cutter::NpmAccount::Plan::KEPT, carried("invoice").closing.done.first
  end

  def test_says_to_run_it_again_after_a_package_that_npm_refused
    npm_has("invoice" => nil)

    assert_equal [Cutter::NpmAccount::Plan::AGAIN], plan("invoice").closing.again
  end

  private

  def carried(*names)
    # The plan, once the command has carried it out.
    plan(*names).tap { Cutter::CommandLine::ChannelWork.new("npm", it).carry_out(Seen.new) }
  end
end
