# frozen_string_literal: true

require "cutter/npm/artifact"
require "cutter/npm/caller"
require "cutter/npm/delivery"
require "cutter/npm/publishing"
require "cutter/npm/trust"
require "cutter/npm_release"
require "cutter/unpublished_packages"
require "support/artifact_step_test_case"
require "support/fake_npm"
require "support/npm_tarball"

class NpmTestCase < ArtifactStepTestCase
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
    @files = APP
    @artifact = ->(folder) { Cutter::Npm::Artifact.new("npm-packages", folder) }
  end

  private

  attr_reader :npm

  def npm_with(trusted: [MAIN, LINUX, MAC], **)
    @npm = FakeNpm.new(trusted:, **)
  end

  def published(files, releases = { "" => "v0.4.0" })
    @files = files
    publish(releases)
    npm.published
  end

  def publishing(step)
    trust = Cutter::Npm::Trust.new(@npm, @npm, step,
                                   Cutter::Npm::Caller.new("acme/invoice", "ci.yml"))
    Cutter::Npm::Publishing.new(@npm, trust, Cutter::Npm::Delivery.new(@npm, @npm, step), "acme/invoice")
  end

  def kind = Cutter::NpmRelease

  def account = Cutter::UnpublishedPackages
end
