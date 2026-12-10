# frozen_string_literal: true

module Cutter
  class SoleProject
    def initialize(project)
      @project = project
    end

    def problem = nil

    def to_a = [@project]

    def of_tag(_name) = @project

    def of_branch(_name) = []

    def release_branches = []
  end
end
