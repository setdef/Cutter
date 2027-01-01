# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/rubygems/trusted_publishing"
require "cutter/step"
require "support/recording_publisher"

class RubyGemsTrustedPublishingTest < Minitest::Test
  PUBLISHING = lambda do |recorder, out|
    Cutter::RubyGems::TrustedPublishing.new(recorder, recorder, Cutter::Step.new({}, out))
  end

  def test_asks_for_one_token_and_one_key_while_the_key_lasts
    recorder = RecordingPublisher.new
    PUBLISHING.call(recorder, StringIO.new).then { |publishing| %w[a b].each { publishing.push(it) } }

    assert_equal ["token for rubygems.org", "key for id.token", "push a with rubygems_key", "push b with rubygems_key"],
                 recorder.asked
  end

  def test_masks_the_token_and_the_key
    out = StringIO.new
    recorder = RecordingPublisher.new
    PUBLISHING.call(recorder, out).push("a")

    assert_equal "::add-mask::id.token\n::add-mask::rubygems_key\n", out.string
  end

  def test_asks_nothing_before_a_push
    recorder = RecordingPublisher.new
    PUBLISHING.call(recorder, StringIO.new)

    assert_empty recorder.asked
  end
end
