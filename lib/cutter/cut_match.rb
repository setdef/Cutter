# frozen_string_literal: true

require_relative "record_match"
require_relative "settings_file"

module Cutter
  class CutMatch < RecordMatch
    private

    def differing(input)
      "the release workflow has a #{input} input, which the cut workflow doesn't read, so Cutter releases nothing: " \
        "move #{input} into #{SettingsFile::PATH}, which both read"
    end
  end
end
