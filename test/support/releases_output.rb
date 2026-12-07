# frozen_string_literal: true

require "json"
require "support/step_environment"

module ReleasesOutput
  VERSIONED = /v(?=\d+\.\d+\.\d+\z)/

  def self.published(tag, commit: StepEnvironment::SHA)
    # The outputs of a run that published the tag's release.
    "commit=#{commit}\nversion=#{tag.split(VERSIONED).last}\ntag=#{tag}\npublished=true\nrecord=true\n" \
      "#{line(tag, commit:)}"
  end

  def self.line(*tags, commit: StepEnvironment::SHA)
    # The releases output of a run that published each tag from the one commit.
    releases = tags.to_h do |tag|
      prefix, version = tag.split(VERSIONED)
      [prefix.to_s, { tag:, version:, commit: }]
    end
    "releases=#{JSON.generate(releases)}\n"
  end
end
