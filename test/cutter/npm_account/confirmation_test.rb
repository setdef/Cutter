# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/confirmation"
require "support/site_test_case"

class NpmAccountConfirmationTest < SiteTestCase
  CONSOLE = Data.define(:err, :input)
  Reply = Data.define(:link, :result)

  def initialize(name)
    super
    @pauses = []
  end

  def test_shows_the_link_once_and_gives_the_code_of_the_person_who_confirmed
    stand_in.on("GET /-/v1/done?a=1", { "token" => "once" })

    assert_equal "once", code
    assert_equal ["Confirm with your second factor: https://npm/auth/1", Cutter::NpmAccount::Confirmation::SKIP,
                  "Cutter: GET #{stand_in.url}/-/v1/done, until you have confirmed"], log.string.lines(chomp: true)
  end

  def test_gives_up_on_a_person_after_ten_minutes_and_waits_no_second_time
    assert_equal [Cutter::NpmAccount::Confirmation::LATE] * 2, late(confirmation)
    assert_equal 598, @pauses.sum
  end

  def test_asks_no_other_site_than_npms
    assert_raises(Cutter::GitHub::Error) { code(result: "https://example.com/-/v1/done") }
  end

  private

  def late(asking)
    stand_in.on("GET /-/v1/done?a=1", {}, 202)
    Array.new(2) { assert_raises(Cutter::Npm::Refusal) { code(from: asking) }.message }
  end

  def confirmation
    asking = Cutter::NpmAccount::Confirmation
    patience = Cutter::Patience.new(asking::LOOKS, asking::PAUSE, wait: ->(seconds) { @pauses << seconds })
    asking.new(stand_in.url, CONSOLE.new(log, nil), patience:)
  end

  def code(result: "#{stand_in.url}/-/v1/done?a=1", from: confirmation)
    from.code(Reply.new("https://npm/auth/1", result))
  end
end
