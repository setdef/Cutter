# frozen_string_literal: true

module Cutter
  module MakerLine
    FORM = %r{^(?<run>\S+/actions/runs/(?<id>\d+)) made this commit\.$}

    def self.write(run) = "#{run} made this commit."

    def self.run(message) = message[FORM, :run]

    def self.id(message) = message[FORM, :id]
  end
end
