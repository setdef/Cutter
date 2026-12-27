# frozen_string_literal: true

require_relative "branch_records"
require_relative "caller_repository"
require_relative "earlier_records"
require_relative "per_push_workflow"
require_relative "recorded_release"
require_relative "released_project"

module Cutter
  class ReleaseToRecord
    def initialize(env, log, date)
      @env = env
      @log = log
      @date = date
      @branch = nil
    end

    def problem(github) = branch(github).problem

    def recordings(github, checkouts, commands)
      name = branch(github).name.to_s
      ReleasedProject.new(github, release).recordings(checkouts.call(name)) do |project|
        command = commands.call(@env.settings.record_command)
        BranchRecords.new(record: record(github), project:, trunk:, log: @log).on(name, checkouts, command)
      end
    end

    def per_push(github) = PerPushWorkflow.of(@env, github)

    def stable(github) = release.stable(github)

    private

    def record(github)
      repository_url = CallerRepository.url(@env)
      recorded = release
      record = recorded.record(github, @date, repository_url)
      # Each release is recorded on trunk, whichever branch it is from.
      return record if branch(github).name == trunk

      record.on_line(EarlierRecords.new(github, recorded, repository_url))
    end

    def trunk = @env.settings.branches.trunk

    def release = RecordedRelease.new(@env).of(@env.settings.packages)

    def branch(github) = @branch ||= release.branch(github)
  end
end
