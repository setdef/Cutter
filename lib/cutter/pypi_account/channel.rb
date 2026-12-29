# frozen_string_literal: true

require_relative "../command_line/relayed"
require_relative "../command_line/repository_name"
require_relative "../pypi/index"
require_relative "../recipes_account/gate"
require_relative "pages"
require_relative "person"
require_relative "plan"
require_relative "publisher"
require_relative "selection"
require_relative "visits"

module Cutter
  module PyPIAccount
    class Channel
      # Cutter's action that publishes to PyPI.
      CALLED = "pypi"

      def initialize(github: "https://api.github.com", pypi: "https://pypi.org", program: "gh")
        @github = github
        @pypi = pypi
        @program = program
      end

      def plan(words, project)
        names = Selection.new(words, project).names
        job = project.step(CALLED)
        CommandLine::Relayed.refusing { visiting(names, job, project) }
      end

      private

      def visiting(names, job, project)
        gate = RecipesAccount::Gate.new(project, job, "pypi", program: @program)
        publisher = Publisher.new(name(gate, project), job)
        person = Person.new(project.console)
        visits = Visits.new(index(project), Pages.new(@pypi, publisher), person).of(names)
        Plan.new(publisher, [gate.task(publisher.repository), *visits], person, gate)
      end

      def name(gate, project) = CommandLine::RepositoryName.new(gate.reading(@github), project, "PyPI").to_s

      def index(project) = PyPI::Index.new(@pypi, project.console.err)
    end
  end
end
