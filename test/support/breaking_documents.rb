# frozen_string_literal: true

module BreakingDocuments
  # Settings files of the `breaking` key, for SettingsDocuments to take in:
  # the two values a project can use, and values it can't.
  USABLE = ["breaking: auto-release\n", "breaking: pre-release\n"].freeze
  UNUSABLE = ["breaking: prerelease\n", "breaking: true\n", "breaking: null\n"].freeze
end
