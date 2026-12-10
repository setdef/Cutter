# frozen_string_literal: true

require_relative "settings_file"

module Cutter
  class RecordAllowance
    # A record-command is the caller's code, so Cutter can't tell what the
    # changes it makes reach.
    COMMANDED = "the project has a record-command, whose changes Cutter can't judge"
    # A job that calls this workflow gives it none of the release workflow's
    # inputs, so only settings read from the file say whether the project
    # has a record-command.
    UNREAD = "Cutter reads a project's record-command only from #{SettingsFile::PATH}, and the commit has no " \
             "such file that holds any of the release workflow's settings, so Cutter can't tell whether one made " \
             "part of it".freeze

    def self.of(settings, file, name) = file.equal?(settings) ? new(settings, name) : UNREAD

    def initialize(settings, name)
      @project = settings.packages.of_tag(name)
      @tag = @project.tag(name)
      @command = settings.record_command
    end

    def problem = @tag.problem || (COMMANDED unless @command.empty?)

    def allows?(change, path) = path == changelog && change.rewritten?(path)

    def kind = "record"

    def said = "it records #{@tag} in #{changelog} and changes nothing else"

    def limit = "a commit that records a release changes only #{changelog}"

    private

    def changelog = @project.changelog
  end
end
