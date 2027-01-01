# frozen_string_literal: true

require "cutter/rubygems/refusal"

class FakeRegistry
  # What the fake RubyGems.org answers a push: `:pushed`, `:taken`,
  # `:limited`, or a message it refuses with.
  Answer = Struct.new(:kind) do
    def pushed? = kind == :pushed

    def taken? = kind == :taken

    def limited? = kind == :limited

    def refusal = Cutter::RubyGems::Refusal.new(kind)
  end

  attr_reader :pushed

  def initialize(answers = [])
    @answers = answers
    @pushed = []
  end

  def reached?
    # A test that passes the fake straight to a gem sends every file.
    false
  end

  def push(bytes)
    # Each push takes the next answer, and once they run out, the fake takes
    # every gem.
    @pushed << bytes
    Answer.new(@answers.shift || :pushed)
  end
end
