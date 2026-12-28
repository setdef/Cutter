# frozen_string_literal: true

require "yaml"

module RecipeWorkflow
  private

  def workflow
    YAML.safe_load_file(File.expand_path("../../.github/workflows/#{self.class::NAME}.yml", __dir__))
  end

  def job = workflow.dig("jobs", self.class::PUSHES)

  def steps = job.fetch("steps").to_h { [it["name"], it] }

  def publish = steps.fetch("Publish to #{self.class::MANAGER}")
end
