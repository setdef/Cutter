# frozen_string_literal: true

require "json"
require "stringio"
require "cutter/folder"
require "cutter/npm/artifact"
require "cutter/npm/caller"
require "cutter/npm/delivery"
require "cutter/npm/publishing"
require "cutter/npm/trust"
require "cutter/npm_step"
require "cutter/step"
require "support/artifact_folder"
require "support/fake_npm"
require "support/npm_tarball"
require "support/recording_desk"
require "support/step_environment"

class NpmTestCase < Minitest::Test
  MAIN = "@acme/invoice"
  LINUX = "@acme/invoice-linux-x64"
  MAC = "@acme/invoice-darwin-arm64"
  TARBALL = lambda do |name, version, **more|
    NpmTarball.of({ repository: "github:acme/invoice", name:, version:, **more })
  end
  # What `fledge build` writes for an app of two platforms.
  APP = { "main.tgz" => TARBALL.call(MAIN, "0.4.0", optionalDependencies: { LINUX => "0.4.0", MAC => "0.4.0" }),
          "linux.tgz" => TARBALL.call(LINUX, "0.4.0"), "mac.tgz" => TARBALL.call(MAC, "0.4.0") }.freeze

  def initialize(name)
    super
    @npm = FakeNpm.new(trusted: [MAIN, LINUX, MAC])
    @desk = RecordingDesk.new
    @out = StringIO.new
    @files = APP
  end

  private

  attr_reader :npm, :desk, :out

  def npm_with(trusted: [MAIN, LINUX, MAC], **)
    @npm = FakeNpm.new(trusted:, **)
  end

  def built(files)
    @files = files
  end

  def published(files, releases = { "" => "v0.4.0" })
    @files = files
    publish(releases)
    npm.published
  end

  def publish(releases = { "" => "v0.4.0" })
    output = JSON.generate(releases.transform_values { { tag: it } })
    summarized { |artifact, step| Cutter::NpmStep.new(output, step, @desk).run(artifact, publishing(step)) }
  end

  def summarized(&)
    # What the block returns for the artifact and a step, and what the step
    # wrote in the summary.
    ArtifactFolder.open(@files) { stepped(Cutter::Npm::Artifact.new("npm-packages", Cutter::Folder.new(it)), &) }
  end

  def stepped(artifact)
    StepEnvironment.open do |env|
      [yield(artifact, Cutter::Step.new(env, @out)), File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end

  def publishing(step)
    trust = Cutter::Npm::Trust.new(@npm, @npm, step,
                                   Cutter::Npm::Caller.new("acme/invoice", "ci.yml"))
    Cutter::Npm::Publishing.new(@npm, trust, Cutter::Npm::Delivery.new(@npm, @npm, step), "acme/invoice")
  end

  def warnings
    out.string.lines(chomp: true).grep(/\A::warning::/).map { it.delete_prefix("::warning::Cutter can't publish v0.4.0 to npm: ") }
  end
end
