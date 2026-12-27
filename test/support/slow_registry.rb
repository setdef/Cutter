# frozen_string_literal: true

require "cutter/npm/listed"

# Time that passes only as it is told to, with the pauses taken.
StoppedClock = Struct.new(:time, :pauses) do
  def now = time

  def pass(seconds) = self.time += seconds

  def pause(seconds)
    pauses << seconds
    pass(seconds)
  end
end

# npm that serves a package from `from` seconds after the start on, where each
# look takes `cost` seconds of the clock.
SlowRegistry = Struct.new(:from, :clock, :cost) do
  def unlogged = self

  def find(_name, _version)
    Cutter::Npm::Listed.new(clock.pass(cost) < from ? {} : { "version" => "0.4.0" })
  end
end
