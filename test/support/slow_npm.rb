# frozen_string_literal: true

require "cutter/npm/listed"
require "support/fake_npm"

class SlowNpm < FakeNpm
  def initialize(late: {}, failing: {}, **)
    # A package in `late` shows only from that many looks after its publish,
    # and the first look at one in `failing` raises its error.
    super(**)
    @late = late.dup
    @failing = failing.dup
    @events = []
  end

  # Each publish, and each look at a published package, in turn.
  attr_reader :events

  def unlogged = self

  def find(name, version)
    return super unless @events.include?("publish #{name}")

    hidden?(name) ? Cutter::Npm::Listed.new({}) : super
  end

  def publish(package, tag)
    @events << "publish #{package.name}"
    super
  end

  private

  def hidden?(name)
    @events << "look #{name}"
    fail_once(name)
    looks = @late.fetch(name, 0)
    @late[name] = looks - 1
    looks.positive?
  end

  def fail_once(name)
    error = @failing.delete(name)
    raise error if error
  end
end
