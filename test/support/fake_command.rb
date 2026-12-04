# frozen_string_literal: true

class FakeCommand
  attr_reader :runs, :texts

  def initialize(&effect)
    @effect = effect
    @runs = []
    @texts = []
  end

  def call(text)
    # The record step gives the command's text from the settings.
    @texts << text
    self
  end

  def problem(_folder, variables)
    @runs << variables
    @effect&.call(variables)
  end
end
