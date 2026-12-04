# frozen_string_literal: true

class BuildStamp
  def initialize(line, stamped)
    @line = line
    @stamped = stamped
    @pattern = /^( *)#{Regexp.escape(line)}$/
  end

  def on(text)
    return unless text.scan(@pattern).one?

    text.sub(@pattern) { "#{::Regexp.last_match(1)}#{@stamped}" }
  end

  def to_s = @line
end
