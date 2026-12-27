# frozen_string_literal: true

module Cutter
  module Anonymous
    def self.with
      # git asks no helper of the computer's for a name or a password.
      yield ["-c", "credential.helper="]
    end
  end
end
