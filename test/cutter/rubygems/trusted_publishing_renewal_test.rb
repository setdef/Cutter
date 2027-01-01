# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/rubygems/trusted_publishing"
require "cutter/step"
require "support/recording_publisher"

class RubyGemsTrustedPublishingRenewalTest < Minitest::Test
  NOW = Time.utc(2027, 1, 1, 12)

  class Run
    Clock = Struct.new(:now)

    def initialize(expires_at:, out:)
      @publisher = RecordingPublisher.new(expires_at:)
      @clock = Clock.new
      step = Cutter::Step.new({}, out)
      @publishing = Cutter::RubyGems::TrustedPublishing.new(@publisher, @publisher, step, clock: @clock)
    end

    def self.keys_by(seconds, expires_at: NOW + 900, out: StringIO.new)
      new(expires_at:, out:).keys_after(NOW, NOW + seconds)
    end

    def keys_after(*times)
      times.each { push_at(it) }
      @publisher.asked.count("key for id.token")
    end

    private

    def push_at(time)
      @clock.now = time
      @publishing.push("a")
    end
  end

  def test_asks_for_another_token_and_key_five_minutes_before_the_key_expires
    assert_equal 2, Run.keys_by(600)
  end

  def test_keeps_a_key_that_expires_in_more_than_five_minutes
    assert_equal 1, Run.keys_by(599)
  end

  def test_takes_a_key_with_no_time_to_work_for_fifteen_minutes_from_when_it_asked
    assert_equal([1, 2], [599, 600].map { Run.keys_by(it, expires_at: nil) })
  end

  def test_masks_each_new_token_and_key
    out = StringIO.new
    Run.keys_by(600, out:)

    assert_equal "::add-mask::id.token\n::add-mask::rubygems_key\n" * 2, out.string
  end
end
