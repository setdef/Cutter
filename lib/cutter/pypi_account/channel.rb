# frozen_string_literal: true

require_relative "../command_line/relayed"
require_relative "../command_line/repository_name"
require_relative "../pypi/index"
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

      def initialize(github: "https://api.github.com", pypi: "https://pypi.org")
        @github = github
        @pypi = pypi
      end

      def plan(words, project)
        names = Selection.new(words, project).names
        job = project.step(CALLED)
        CommandLine::Relayed.refusing { visiting(names, job, project) }
      end

      private

      def visiting(names, job, project)
        publisher = Publisher.new(CommandLine::RepositoryName.new(@github, project, "PyPI").to_s, job)
        console = project.console
        person = Person.new(console)
        index = PyPI::Index.new(@pypi, console.err)
        Plan.new(publisher, Visits.new(index, Pages.new(@pypi, publisher), person).of(names), person)
      end
    end
  end
end
