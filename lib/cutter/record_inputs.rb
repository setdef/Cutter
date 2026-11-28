# frozen_string_literal: true

require_relative "caller_command"
require_relative "changelog_file"
require_relative "checkout"
require_relative "git"
require_relative "history"
require_relative "record_command"
require_relative "recording"
require_relative "release_record"
require_relative "remote"
require_relative "tag"

module Cutter
  class RecordInputs
    BRANCH = "trunk"

    def initialize(env, log, date)
      @env = env
      @log = log
      @date = date
    end

    def tag = Tag.new(@env.fetch("GITHUB_REF_NAME"))

    def workflow
      # A workflow's ref is its repository, its path, and the run's ref, such
      # as `acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0`.
      File.basename(@env.fetch("CUTTER_WORKFLOW_REF").split("@").first.to_s)
    end

    def checkout(folder, credentials)
      remote = Remote.new(url: "#{repository_url}.git", branch: BRANCH, credentials:, log: @log)
      Checkout.new(Git.new(folder, @log), folder, remote)
    end

    def command = CallerCommand.new(@env.fetch("CUTTER_RECORD_COMMAND"), @log)

    def recording(github, checkout, command)
      Recording.new(checkout:, path:, record: record(github), command: RecordCommand.new(command, variables(github)),
                    log: @log)
    end

    private

    def path = @env.fetch("CUTTER_CHANGELOG")

    def commit = @env.fetch("GITHUB_SHA")

    def repository_url = "#{@env.fetch('GITHUB_SERVER_URL')}/#{@env.fetch('GITHUB_REPOSITORY')}"

    def record(github)
      ReleaseRecord.new(tag:, date: @date, listed: ChangelogFile.new(github, path, commit).changes, repository_url:)
    end

    def variables(github)
      previous = History.new(github, commit).latest&.version
      { "CUTTER_VERSION" => tag.version.to_s, "CUTTER_PREVIOUS_VERSION" => previous.to_s }
    end
  end
end
