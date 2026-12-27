# frozen_string_literal: true

require "stringio"

class Keyboard < StringIO
  # The lines a person typed that the terminal didn't show.
  attr_reader :hidden

  def self.typing(*lines) = new(lines.map { "#{it}\n" }.join)

  def initialize(text)
    super
    @hidden = []
  end

  def tty? = true

  def getpass
    line = gets&.chomp
    @hidden << line
    line
  end
end
