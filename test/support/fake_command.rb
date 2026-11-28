# frozen_string_literal: true

# A record-command, for the tests of the record step, that does what its
# block does with the variables it is run with, and returns the block's
# problem. It records the variables of each run.
class FakeCommand
  attr_reader :runs

  def initialize(&effect)
    @effect = effect
    @runs = []
  end

  def problem(_folder, variables)
    @runs << variables
    @effect&.call(variables)
  end
end
