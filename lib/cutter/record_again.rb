# frozen_string_literal: true

module Cutter
  module RecordAgain
    ADVICE = "a later run of the release job records it"

    def self.to(message) = "#{message}; #{ADVICE}"
  end
end
