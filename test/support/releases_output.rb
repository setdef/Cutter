# frozen_string_literal: true

require "json"
require "support/step_environment"

module ReleasesOutput
  VERSIONED = /v(?=\d+\.\d+\.\d+\z)/

  def self.of(*tags, commit: StepEnvironment::SHA)
    # The releases output of a run that published each tag from the one commit.
    JSON.generate(tags.to_h do |tag|
      prefix, version = tag.split(VERSIONED)
      [prefix.to_s, { tag:, version:, commit: }]
    end)
  end
end
