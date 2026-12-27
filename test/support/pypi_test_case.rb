# frozen_string_literal: true

require "cutter/built_files"
require "cutter/pypi/publishing"
require "cutter/pypi/trust"
require "cutter/pypi_release"
require "cutter/unpublished_wheels"
require "support/artifact_step_test_case"
require "support/fake_pypi"

class PyPITestCase < ArtifactStepTestCase
  LINUX = "invoice-0.4.0-py3-none-manylinux_2_28_x86_64.whl"
  MAC = "invoice-0.4.0-py3-none-macosx_11_0_arm64.whl"
  WINDOWS = "invoice-0.4.0-py3-none-win_amd64.whl"
  # What `fledge build` writes for an app of three platforms, the largest of
  # which is macOS's.
  APP = { LINUX => "linux", MAC => "macos bytes", WINDOWS => "win" }.freeze
  TOKEN = "token 1 for id for pypi"

  def initialize(name)
    super
    @pypi = FakePyPI.new
    @files = APP
    @artifact = ->(folder) { Cutter::BuiltFiles.new("wheels", folder, ".whl") }
  end

  private

  attr_reader :pypi

  def pypi_with(**)
    @pypi = FakePyPI.new(**)
  end

  def publishing(step)
    Cutter::PyPI::Publishing.new(@pypi, Cutter::PyPI::Trust.new(@pypi, @pypi, step), @pypi, step)
  end

  def kind = Cutter::PyPIRelease

  def account = Cutter::UnpublishedWheels
end
