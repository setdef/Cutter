# frozen_string_literal: true

module FlagDocuments
  # Settings files of a key that only a settings file gives and whose value
  # is true or false, for SettingsDocuments to take in.
  KEYS = %w[tags-without-v mark-prereleases].freeze

  USABLE = KEYS.flat_map { |key| ["#{key}: true\n", "#{key}: false\n"] }.freeze

  UNUSABLE = KEYS.flat_map { |key| ["#{key}: \"true\"\n", "#{key}: null\n", "#{key}: []\n"] }.freeze
end
