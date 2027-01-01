# frozen_string_literal: true

require_relative "../recipes_account/gate"
require_relative "../rubygems/publisher"
require_relative "chosen_gems"
require_relative "fetched_gems"
require_relative "public_repository"
require_relative "rubygems_opening"
require_relative "rubygems_plan"
require_relative "rubygems_setup"
require_relative "rubygems_task"

module Cutter
  module CommandLine
    class RubyGemsProject
      WORKFLOW = "rubygems.yml"

      def initialize(project, github, program)
        @job = project.job(WORKFLOW)
        @gate = RecipesAccount::Gate.new(project, @job, "rubygems", program:)
        @repository = PublicRepository.new(@gate.reading(github), project)
      end

      def plan(packages, site)
        session = site.session
        fetched = FetchedGems.new(@repository.files)
        tasks = tasks(packages, site.catalog, RubyGemsSetup.new(fetched, publisher, session))
        opening = RubyGemsOpening.new(@gate, session, fetched, tasks)
        RubyGemsPlan.new(to_s, [@gate.task(@repository.name), *tasks], opening)
      end

      def to_s = "#{@repository.name} and its workflow #{@job.workflow}"

      private

      def tasks(packages, catalog, setup) = gems(packages).map { RubyGemsTask.of(it, catalog, setup) }

      def gems(packages) = ChosenGems.new(@repository.gems, packages).to_a

      def publisher = RubyGems::Publisher.new(@repository.name, @job.environment)
    end
  end
end
