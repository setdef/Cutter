# frozen_string_literal: true

require "stringio"
require "cutter/cut_command"
require "support/cut_run"
require "support/fake_checkout"
require "support/fake_github"
require "support/invoice_repository"
require "support/step_environment"

class CutRunTestCase < Minitest::Test
  # Runs the cut step for trunk at acme/invoice's commit 4f2a9c1, whose
  # changelog calls for v0.4.0, and whose version file states 0.3.2.
  SHA = StepEnvironment::SHA
  CUT = "7c6b5a4#{'0' * 33}".freeze
  GEM = "lib/invoice/version.rb"
  SETTINGS = "version-files:\n  - {path: #{GEM}, kind: version.rb}\n".freeze
  HELD = InvoiceRepository::HELD.merge(tags: { "v0.3.2" => InvoiceRepository::RELEASED }).freeze

  def initialize(name)
    super
    @out = StringIO.new
    @ran = nil
    @github = nil
    hold
  end

  private

  attr_reader :github, :out, :ran

  def hold(texts = {}, **state)
    at = { ".config/cutter.yml" => SETTINGS, GEM => ruby("0.3.2"), **texts }.transform_keys { [it, SHA] }
    @github = FakeGitHub.new(**HELD, files: HELD.fetch(:files).merge(at), **state)
  end

  def cut(branch = "trunk", variables = {})
    kept = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => branch, **variables }
    StepEnvironment.open(kept) { |env| run_in(env.except(*Cutter::InputSettings::DEFAULTS.keys)) }
  end

  def run_in(env)
    status = Cutter::CutCommand.new(env, @out, ->(_) { FakeCheckout.new({}) }).run(@github)
    @ran = CutRun.read(status, env)
  end

  def written = github.cut.map { [it.message, it.files] }

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)
end
