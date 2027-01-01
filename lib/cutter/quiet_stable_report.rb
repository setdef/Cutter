# frozen_string_literal: true

require_relative "stable_report"

module Cutter
  class QuietStableReport < StableReport
    def already(_summary) = unsaid
  end
end
