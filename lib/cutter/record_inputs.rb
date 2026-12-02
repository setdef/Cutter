# frozen_string_literal: true

require_relative "branch_records"
require_relative "caller_command"
require_relative "checkouts"
require_relative "new_changes"
require_relative "project"
require_relative "record_command"
require_relative "release_branch"
require_relative "release_record"
require_relative "tag"

module Cutter
  class RecordInputs
    def initialize(env, log, date)
      @env = env
      @log = log
      @date = date
      @branch = nil
    end

    def tag = Tag.new(@env.fetch("GITHUB_REF_NAME"))

    def workflow
      # A workflow's ref is its repository, its path, and the run's ref, such
      # as `acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0`.
      File.basename(@env.fetch("CUTTER_WORKFLOW_REF").split("@").first.to_s)
    end

    def checkouts(folder, credentials) = Checkouts.new(url: "#{repository_url}.git", folder:, credentials:, log: @log)

    def command = CallerCommand.new(@env.fetch("CUTTER_RECORD_COMMAND"), @log)

    def problem(github) = branch(github).problem

    def recordings(github, checkouts, command)
      news = news(github)
      record = ReleaseRecord.new(tag:, date: @date, news:, repository_url:)
      records = BranchRecords.new(record:, path:, log: @log)
      records.on(branch(github).name.to_s, checkouts, RecordCommand.of(command, tag.version, news.previous_version))
    end

    private

    def path = @env.fetch("CUTTER_CHANGELOG")

    def commit = @env.fetch("GITHUB_SHA")

    def repository_url = "#{@env.fetch('GITHUB_SERVER_URL')}/#{@env.fetch('GITHUB_REPOSITORY')}"

    def branch(github) = @branch ||= ReleaseBranch.new(github, tag, commit)

    def news(github) = NewChanges.at(github, Project.new(path), commit)
  end
end
