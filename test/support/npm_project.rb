# frozen_string_literal: true

require "cutter/settings_text"

# The clone of acme/invoice that `cutter connect npm` runs in, whose remote has
# the owner in capitals, and whose job names `environment`.
NpmProject = Data.define(:console, :environment)

class NpmProject
  Job = Data.define(:environment) do
    def workflow = "ci.yml"

    def place = ".github/workflows/ci.yml"

    def given(_section, _key) = "npm-packages"
  end
  # One project, with the default settings.
  ONE = Cutter::SettingsText.new("trunk: trunk\n").settings.packages.to_a

  def name = "ACME/invoice"

  def job(_workflow) = Job.new(environment)

  def packages = ONE
end
