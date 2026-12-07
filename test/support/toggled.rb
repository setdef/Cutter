# frozen_string_literal: true

require "cutter/toggles"

module Toggled
  def self.on(*names)
    # Each test of a class that includes this module runs with the toggles
    # `names` on, as a release that turns them on runs.
    Module.new do
      define_method(:run) { Cutter::Toggles.with(*names) { super() } }
    end
  end
end
