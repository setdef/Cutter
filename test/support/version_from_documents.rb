# frozen_string_literal: true

module VersionFromDocuments
  # Settings files that declare the line of the version, as
  # SettingsDocuments lists them.
  USABLE = [
    "version-from: {path: runtime/sources.yml, below: \"ruby:\", before: \"  version: \", after: \"\"}\n",
    "version-from: {path: lib/rubies/version.rb, kind: version.rb}\n",
    "version-from: {path: Gemfile.lock, kind: Gemfile.lock, name: rubies}\n",
    "version-from: {path: VERSION, before: \"\", after: \"\"}\nversion-files: []\n",
    "version-from: {path: VERSION, before: \"\", after: \"\"}\npackages: []\ntags-without-v: true\n"
  ].freeze

  UNUSABLE = [
    "version-from: []\n",
    "version-from: [{path: VERSION, kind: version.rb}]\n",
    "version-from: {kind: version.rb}\n",
    "version-from: {path: VERSION}\n",
    "version-from: {path: VERSION, kind: setup.py}\n",
    "version-from: {path: VERSION, kind: version.rb, before: v}\n",
    "version-from: {path: Cargo.lock, kind: Cargo.lock}\n",
    "version-from: {path: VERSION, before: \"v\\n\", after: \"\"}\n",
    "version-from: {path: VERSION, before: v, after: \"\", pattern: x}\n",
    "version-from: {path: VERSION, kind: version.rb}\nversion-files: [{path: VERSION, kind: version.rb}]\n",
    "version-from: {path: VERSION, kind: version.rb}\npackages: [{prefix: a/, changelog: a.md}]\n"
  ].freeze
end
