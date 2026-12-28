# frozen_string_literal: true

require_relative "backports"
require_relative "branch_names"
require_relative "listed_projects"
require_relative "winget/enrollment"

module Cutter
  class FileSettings
    # What a key that the file leaves out stands for. With no packages, the
    # repository is one project.
    DEFAULTS = { "changelog" => "CHANGELOG.md", "record-command" => "", "per-push-workflow" => "" }.freeze

    def initialize(values)
      @given = values
      @values = DEFAULTS.merge(values)
      @projects = ListedProjects.new(@values, branches)
    end

    def named(branches) = FileSettings.new(@given.merge(branches.to_h))

    def packages = @projects.packages

    def record_command = @values.fetch("record-command")

    def per_push_workflow = @values.fetch("per-push-workflow")

    def branches = BranchNames.read(@values)

    def backports = Backports.read(@values["backports"].to_h)

    def winget = WinGet::Enrollment.read(@values)
  end
end
