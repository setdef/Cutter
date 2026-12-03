# frozen_string_literal: true

class ReleaseNumber
  FORM = /\A\d+\.\d+\.\d+\z/

  def initialize(text)
    raise ArgumentError, "a version is three numbers with dots, not #{text.inspect}" unless FORM.match?(text)

    @text = text
  end

  def newer_than?(other) = (numbers <=> other.split(".").map(&:to_i)) == 1

  def to_s = @text

  private

  def numbers = @text.split(".").map(&:to_i)
end
