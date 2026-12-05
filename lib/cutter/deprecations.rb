# frozen_string_literal: true

module Cutter
  class Deprecations
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/release.md"
    INPUTS = "The changelog, packages, record-command, title, and release-without-tag inputs are deprecated, and a " \
             "later major version of Cutter will remove them. `cutter init` moves them into .config/cutter.yml, " \
             "which the release and version workflows both read: #{REFERENCE}#the-settings-file".freeze
    RECORD_COMMAND = "record-command is deprecated, and a later major version of Cutter will remove it. " \
                     "version-files in .config/cutter.yml keeps your version files in step before the tag: " \
                     "#{REFERENCE}#version-files".freeze

    def initialize(settings)
      @settings = settings
    end

    def announce(step) = notices.each { step.notice(it) }

    private

    def notices
      [(INPUTS if @settings.inputs_given?), (RECORD_COMMAND unless @settings.record_command.empty?)].compact
    end
  end
end
