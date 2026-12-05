# frozen_string_literal: true

require_relative "project"

module Cutter
  class SoleProject
    def initialize(changelog, version_files = nil)
      @project = Project.new(changelog, version_files)
    end

    def problem = nil

    def to_a = [@project]

    def of_tag(_name) = @project

    def of_branch(_name) = []

    def release_branches = []
  end
end
