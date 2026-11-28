# frozen_string_literal: true

require_relative "caller_command"
require_relative "changelog_file"
require_relative "checkout"
require_relative "git"
require_relative "history"
require_relative "new_changes"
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
      news = news(github)
      Recording.new(checkout:, path:, record: record(news), command: RecordCommand.new(command, variables(news)),
                    log: @log)
    end

    private

    def path = @env.fetch("CUTTER_CHANGELOG")

    def commit = @env.fetch("GITHUB_SHA")

    def repository_url = "#{@env.fetch('GITHUB_SERVER_URL')}/#{@env.fetch('GITHUB_REPOSITORY')}"

    def news(github) = NewChanges.new(ChangelogFile.new(github, path, commit), History.new(github, commit))

    def record(news)
      ReleaseRecord.new(tag:, date: @date, news:, repository_url:)
    end

    def variables(news)
      { "CUTTER_VERSION" => tag.version.to_s, "CUTTER_PREVIOUS_VERSION" => news.previous_version.to_s }
    end
  end
end
