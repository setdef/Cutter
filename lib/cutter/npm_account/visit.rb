# frozen_string_literal: true

require_relative "../npm/registry"
require_relative "account"
require_relative "built_release"
require_relative "confirmation"
require_relative "first_builds"
require_relative "plan"
require_relative "release_runs"
require_relative "setups"
require_relative "stay"

module Cutter
  module NpmAccount
    class Visit
      def initialize(project, shell, gate)
        @project = project
        @shell = shell
        @gate = gate
      end

      def plan(names, workflow)
        registry = Npm::Registry.new(@shell.url, err)
        setups = Setups.new(registry, account, builds(workflow)).of(names, workflow)
        Plan.new(workflow.to_s, @gate.task(workflow.repository), setups, Stay.new(@shell, err))
      end

      private

      def console = @project.console

      def err = console.err

      def builds(workflow)
        repository = workflow.repository
        runs = ReleaseRuns.new(@gate.gh, repository, workflow.artifact)
        FirstBuilds.new(BuiltRelease.new(runs, @shell.home, @project.packages), repository)
      end

      def account = Account.new(@shell, Confirmation.new(@shell.url, console))
    end
  end
end
