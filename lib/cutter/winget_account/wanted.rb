# frozen_string_literal: true

require "English"
require_relative "../command_line/connecting_jobs"
require_relative "../command_line/named_secret"
require_relative "../command_line/refusal"
require_relative "contract"
require_relative "setup"

module Cutter
  module WinGetAccount
    class Wanted
      WORKFLOW = "winget.yml"
      OPEN = "the job in %s names no environment, and then a workflow on any branch could read the token; give it " \
             "environment: winget under with:, and run this again"

      def self.of(project)
        account = project.winget.account
        # What the clone lacks shows before anything asks the network.
        raise Contract.settings(project.name) if account.empty?

        new(account, job(project), project.reverts?)
      end

      def self.job(project)
        project.job(WORKFLOW)
      rescue CommandLine::ConnectingJobs::Missing
        raise Contract.job($ERROR_INFO), cause: nil
      end

      def initialize(account, job, heard)
        @account = account
        @job = job
        @heard = heard
        @secret = CommandLine::NamedSecret.new(job, "account-token", "WINGET_TOKEN").name
        raise CommandLine::Refusal, format(OPEN, job.place) if job.environment.empty?
      end

      def setup(project)
        Setup.new(project:, workflow: @job.workflow, environment: @job.environment, secret: @secret,
                  account: @account, heard: @heard)
      end
    end
  end
end
