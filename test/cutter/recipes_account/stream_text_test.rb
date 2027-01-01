# frozen_string_literal: true

require "test_helper"
require "timeout"
require "cutter/recipes_account/said"
require "cutter/recipes_account/stream_text"

class RecipesStreamTextTest < Minitest::Test
  # A program that was ended, whose streams get `grace` seconds more.
  Ended = Data.define(:grace) do
    def succeeded? = false

    def ended_after = 60
  end

  def self.open_stream
    # Stays open, as a stream does that a program's own program still holds.
    IO.pipe do |reader, writer|
      writer.write("half")
      Timeout.timeout(10) { yield reader }
    end
  end

  def self.ended_stream
    IO.pipe do |reader, writer|
      writer.write("whole")
      writer.close
      yield reader
    end
  end

  def test_gives_the_whole_of_a_stream_that_ended
    self.class.ended_stream do |stream|
      assert_equal "whole", Cutter::RecipesAccount::StreamText.new(stream).within(nil)
    end
  end

  def test_waits_no_longer_than_asked_for_a_stream_that_stays_open
    self.class.open_stream do |stream|
      assert_equal "", Cutter::RecipesAccount::StreamText.new(stream).within(0.01)
    end
  end

  def test_waits_for_the_streams_of_an_ended_program_no_longer_than_it_grants
    self.class.open_stream do |stream|
      said = Cutter::RecipesAccount::Said.of([Cutter::RecipesAccount::StreamText.new(stream)] * 2, Ended.new(0.01))

      refute_predicate said, :done?
    end
  end
end
