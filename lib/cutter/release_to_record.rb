# frozen_string_literal: true

require_relative "branch_records"
require_relative "caller_repository"
require_relative "recorded_release"
require_relative "release_record"

module Cutter
  class ReleaseToRecord
    def initialize(env, log, date)
      @env = env
      @log = log
      @date = date
      @branch = nil
    end

    def problem(github) = @env.settings.problem || branch(github).problem

    def recordings(github, checkouts, commands)
      repository_url = CallerRepository.url(@env)
      record = ReleaseRecord.new(tag: release.tag, date: @date, news: release.news(github), repository_url:)
      command = commands.call(@env.settings.record_command)
      BranchRecords.new(record:, project: release.project, log: @log).on(branch(github).name.to_s, checkouts, command)
    end

    def stable(github) = release.stable(github)

    private

    def release = RecordedRelease.new(@env).of(@env.settings.packages)

    def branch(github) = @branch ||= release.branch(github)
  end
end
