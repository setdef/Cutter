# frozen_string_literal: true

require_relative "file_only_settings"
require_relative "packages"

module Cutter
  class InputSettings
    # A repository of several packages declares each package's version
    # files in the settings file's packages, so the files of one project
    # can't be told whose they are.
    BESIDE_PACKAGES = "the settings file's version-files are those of a repository of one project, and the " \
                      "packages input lists packages: give each package's version-files in the settings file's " \
                      "packages"

    # A declared line states the version of a repository of one project,
    # and a package's version can't be told from it.
    VERSION_FROM_BESIDE_PACKAGES = "the settings file's version-from declares the version of a repository of one " \
                                   "project, and the packages input lists packages: leave version-from out, and let " \
                                   "each package's changelog call for its versions"

    # What each input's variable holds when the caller gave the input no
    # value: GitHub hands a called workflow the input's default then, so a
    # default reads as not given.
    DEFAULTS = { "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "", "CUTTER_TITLE" => "",
                 "CUTTER_RECORD_COMMAND" => "", "CUTTER_RELEASE_WITHOUT_TAG" => "true" }.freeze

    def initialize(env, file_only = FileOnlySettings.new)
      @env = env
      @file_only = file_only
      @packages = nil
    end

    def backports = @file_only.backports

    def problem = packages.problem || (beside_packages unless packages_text.strip.empty?)

    def packages = @packages ||= Packages.read(packages_text, changelog, @file_only)

    def title = @env.fetch("CUTTER_TITLE")

    def record_command = @env.fetch("CUTTER_RECORD_COMMAND")

    def release_without_tag? = @env.fetch("CUTTER_RELEASE_WITHOUT_TAG") == "true"

    def inputs_given? = DEFAULTS.any? { |name, default| @env.fetch(name) != default }

    def recorded = { changelog:, packages: packages_text }

    private

    def changelog = @env.fetch("CUTTER_CHANGELOG")

    def packages_text = @env.fetch("CUTTER_PACKAGES")

    def version_files = @file_only.version_files

    def beside_packages
      return VERSION_FROM_BESIDE_PACKAGES if @file_only.version_from?

      BESIDE_PACKAGES unless version_files.none?
    end
  end
end
