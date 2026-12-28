# frozen_string_literal: true

module DeprecationWords
  # The words of the two notices of a run that gives a deprecated setting, as
  # the reference gives them.
  DOCS = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/release.md"
  INPUTS = "The changelog, packages, record-command, title, and release-without-tag inputs are deprecated, and a " \
           "later major version of Cutter will remove them. `cutter init` moves them into .config/cutter.yml, " \
           "which the release and version workflows both read: #{DOCS}#the-settings-file".freeze
  RECORD_COMMAND = "record-command is deprecated, and a later major version of Cutter will remove it. " \
                   "version-files in .config/cutter.yml keeps your version files in step before the tag: " \
                   "#{DOCS}#version-files".freeze
  # A caller who gave none of the inputs a value other than its default.
  DEFAULTS = { "CUTTER_TITLE" => "", "CUTTER_RELEASE_WITHOUT_TAG" => "true" }.freeze
end
