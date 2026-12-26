# frozen_string_literal: true

class ReleaseNumber
  FORM = /\A\d+\.\d+\.\d+\z/

  def initialize(text)
    raise ArgumentError, "a version is three numbers with dots, not #{text.inspect}" unless FORM.match?(text)

    @text = text
  end

  def to_s = @text
end
