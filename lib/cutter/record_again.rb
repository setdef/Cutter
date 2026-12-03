# frozen_string_literal: true

require_relative "github/error"

module Cutter
  module RecordAgain
    ADVICE = "a later run of the release job records it"

    def self.to(message) = "#{message}; #{ADVICE}"

    def self.helps?(error) = !(error.is_a?(GitHub::Error) && error.repeats?)
  end
end
