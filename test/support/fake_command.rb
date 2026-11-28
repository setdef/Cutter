# frozen_string_literal: true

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
