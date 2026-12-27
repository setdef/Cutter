# frozen_string_literal: true

class FakeValidator
  def initialize(&faults)
    # The block gives what is wrong with a manifest's text.
    @faults = faults
  end

  def faults(file) = @faults.call(File.read(file))
end
