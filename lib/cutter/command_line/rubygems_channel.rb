# frozen_string_literal: true

require_relative "relayed"
require_relative "rubygems_project"
require_relative "rubygems_site"

module Cutter
  module CommandLine
    class RubyGemsChannel
      def initialize(github: "https://api.github.com", rubygems: "https://rubygems.org", program: "gh")
        @github = github
        @rubygems = rubygems
        @program = program
      end

      def plan(packages, project)
        site = RubyGemsSite.new(@rubygems, project.console)
        Relayed.refusing { RubyGemsProject.new(project, @github, @program).plan(packages, site) }
      end
    end
  end
end
