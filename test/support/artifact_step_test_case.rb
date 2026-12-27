# frozen_string_literal: true

require "json"
require "stringio"
require "cutter/artifact_step"
require "cutter/folder"
require "cutter/step"
require "cutter/told_releases"
require "support/artifact_folder"
require "support/recording_desk"
require "support/step_environment"

class ArtifactStepTestCase < Minitest::Test
  def initialize(name)
    # The step of a channel that takes its files from the artifact, whose
    # files `built` gives. A channel's tests say which releases it makes, what
    # tells a person of them, and how it publishes; `@artifact` reads a folder.
    super
    @desk = RecordingDesk.new
    @out = StringIO.new
    @files = {}
    @artifact = nil
  end

  private

  attr_reader :desk, :out

  def built(files)
    @files = files
  end

  def publish(releases = { "" => "v0.4.0" })
    output = JSON.generate(releases.transform_values { { tag: it } })
    summarized { |artifact, step| ended(started(output, step), artifact, step) }
  end

  def started(output, step) = Cutter::ArtifactStep.new(output, kind, step)

  def ended(started, artifact, step)
    started.run(artifact, publishing(step), Cutter::ToldReleases.new(@desk, step, account))
  end

  def summarized(&)
    # What the block returns for the artifact and a step, and what the step
    # wrote in the summary.
    ArtifactFolder.open(@files) { stepped(@artifact.call(Cutter::Folder.new(it)), &) }
  end

  def stepped(artifact)
    StepEnvironment.open do |env|
      [yield(artifact, Cutter::Step.new(env, @out)), File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end

  def warnings = out.string.scan(/^::warning::Cutter can't publish \S+ to \w+: (.*)$/).flatten
end
