# frozen_string_literal: true

require_relative "../recipes_account/gate"
require_relative "../rubygems/publisher"
require_relative "chosen_gems"
require_relative "public_repository"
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
        setup = RubyGemsSetup.new(@repository.files, publisher, session)
        tasks = gems(packages).map { RubyGemsTask.of(it, site.catalog, setup) }
        RubyGemsPlan.new(to_s, [@gate.task(@repository.name), *tasks], session, @gate)
      end

      def to_s = "#{@repository.name} and its workflow #{@job.workflow}"

      private

      def gems(packages) = ChosenGems.new(@repository.gems, packages).to_a

      def publisher = RubyGems::Publisher.new(@repository.name, @job.environment)
    end
  end
end
