# frozen_string_literal: true

module LogLines
  def self.annotations(log) = log.lines.grep(/\A::/).join
end
