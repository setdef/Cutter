# frozen_string_literal: true

require_relative "branch_records"
require_relative "caller_command"
require_relative "caller_workflow"
require_relative "checkouts"
require_relative "input_settings"
require_relative "new_changes"
require_relative "recorded_release"
require_relative "release_branch"
require_relative "release_record"
require_relative "step_env"

module Cutter
  class RecordInputs
    def initialize(env, log, date)
      @env = StepEnv.new(env, InputSettings.new(env))
      @log = log
      @date = date
      @branch = nil
    end

    def tag = tagged.tag

    def workflow = CallerWorkflow.file(@env)

    def checkouts(folder, credentials) = Checkouts.new(url: "#{repository_url}.git", folder:, credentials:, log: @log)

    def command = CallerCommand.new(@env.settings.record_command, @log)

    def problem(github) = branch(github).problem

    def recordings(github, checkouts, command)
      record = ReleaseRecord.new(tag:, date: @date, news: news(github), repository_url:)
      BranchRecords.new(record:, project:, log: @log).on(branch(github).name.to_s, checkouts, command)
    end

    def tagged = released.tagged(packages)

    def project = released.project(packages)

    private

    def packages = @env.settings.packages

    def released = RecordedRelease.new(@env)

    def commit = tagged.commit

    def repository_url = "#{@env.fetch('GITHUB_SERVER_URL')}/#{@env.fetch('GITHUB_REPOSITORY')}"

    def branch(github) = @branch ||= ReleaseBranch.new(github, tag, commit)

    def news(github) = NewChanges.at(github, project, commit)
  end
end
