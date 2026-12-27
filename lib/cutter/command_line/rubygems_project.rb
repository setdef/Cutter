# frozen_string_literal: true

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

      def initialize(project, github)
        @job = project.job(WORKFLOW)
        @repository = PublicRepository.new(github, project)
      end

      def plan(packages, site)
        gems = ChosenGems.new(@repository.gems, packages).to_a
        session = site.session
        setup = RubyGemsSetup.new(@repository.files, publisher, session)
        RubyGemsPlan.new(to_s, gems.map { RubyGemsTask.of(it, site.catalog, setup) }, session)
      end

      def to_s = "#{@repository.name} and its workflow #{@job.workflow}"

      private

      def publisher = RubyGems::Publisher.new(@repository.name, @job.environment)
    end
  end
end
