# frozen_string_literal: true

module Cutter
  module RecordAgain
    ADVICE = "run the release job again to record it"

    def self.to(message) = "#{message}; #{ADVICE}"
  end
end
