# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/rubygems/trusted_publishing"
require "cutter/step"

class RubyGemsTrustedPublishingTest < Minitest::Test
  class Recorder
    # What the fake of GitHub's ID tokens and RubyGems.org was asked, in
    # order.
    attr_reader :asked

    def initialize = @asked = []

    def for(audience) = record("token for #{audience}", "id.token")

    def key(id_token) = record("key for #{id_token}", "rubygems_key")

    def push(key, bytes) = record("push #{bytes} with #{key}", :pushed)

    private

    def record(question, answer)
      @asked << question
      answer
    end
  end

  PUBLISHING = lambda do |recorder, out|
    Cutter::RubyGems::TrustedPublishing.new(recorder, recorder, Cutter::Step.new({}, out))
  end

  def test_asks_for_one_token_and_one_key_for_every_push
    recorder = Recorder.new
    PUBLISHING.call(recorder, StringIO.new).then { |publishing| %w[a b].each { publishing.push(it) } }

    assert_equal ["token for rubygems.org", "key for id.token", "push a with rubygems_key", "push b with rubygems_key"],
                 recorder.asked
  end

  def test_masks_the_token_and_the_key
    out = StringIO.new
    recorder = Recorder.new
    PUBLISHING.call(recorder, out).push("a")

    assert_equal "::add-mask::id.token\n::add-mask::rubygems_key\n", out.string
  end

  def test_asks_nothing_before_a_push
    recorder = Recorder.new
    PUBLISHING.call(recorder, StringIO.new)

    assert_empty recorder.asked
  end
end
