# frozen_string_literal: true

require_relative "branch_records"
require_relative "caller_command"
require_relative "checkouts"
require_relative "new_changes"
require_relative "packages"
require_relative "release_branch"
require_relative "release_record"
require_relative "tagged"

module Cutter
  class RecordInputs
    def initialize(env, log, date)
      @env = env
      @log = log
      @date = date
      @branch = nil
    end

    def tag = project.tag(name)

    def workflow
      # A workflow's ref is its repository, its path, and the run's ref, such
      # as `acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0`.
      File.basename(@env.fetch("CUTTER_WORKFLOW_REF").split("@").first.to_s)
    end

    def checkouts(folder, credentials) = Checkouts.new(url: "#{repository_url}.git", folder:, credentials:, log: @log)

    def command = CallerCommand.new(@env.fetch("CUTTER_RECORD_COMMAND"), @log)

    def problem(github) = branch(github).problem

    def recordings(github, checkouts, command)
      record = ReleaseRecord.new(tag:, date: @date, news: news(github), repository_url:)
      BranchRecords.new(record:, project:, log: @log).on(branch(github).name.to_s, checkouts, command)
    end

    def tagged = Tagged.new(tag, commit)

    def project = Packages.from(@env).of_tag(name)

    private

    def name = @env.fetch("GITHUB_REF_NAME")

    def commit = @env.fetch("GITHUB_SHA")

    def repository_url = "#{@env.fetch('GITHUB_SERVER_URL')}/#{@env.fetch('GITHUB_REPOSITORY')}"

    def branch(github) = @branch ||= ReleaseBranch.new(github, tag, commit)

    def news(github) = NewChanges.at(github, project, commit)
  end
end
