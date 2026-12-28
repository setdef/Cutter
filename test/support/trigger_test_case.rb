# frozen_string_literal: true

require "cutter/input_settings"
require "cutter/trigger"

class TriggerTestCase < Minitest::Test
  PACKAGES = "invoice/ gems/invoice/CHANGELOG.md\ngems/receipt/ gems/receipt/CHANGELOG.md\n"

  PASSED = ->(message) { [:passed, message] }
  STOPPED = ->(message) { [:stopped, message] }

  def self.settings(packages, file = {})
    env = Cutter::InputSettings::DEFAULTS.merge("CUTTER_PACKAGES" => packages)
    Cutter::InputSettings.new(env, Cutter::FileOnlySettings.new(file))
  end

  def initialize(name)
    super
    @env = { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF_TYPE" => "branch" }
  end

  private

  def unpreviewed(branches, packages = "")
    branches.zip(notices(branches, packages)).select { |_, notice| notice }.map(&:first)
  end

  def notices(branches, packages = "")
    settings = TriggerTestCase.settings(packages)
    branches.map { |branch| trigger(branch).notice(settings) }
  end

  def outcome(name, env = {}) = trigger(name, env).admit(passed: PASSED, stopped: STOPPED) { :admitted }

  def trigger(name, env = {}) = Cutter::Trigger.new(@env.merge("GITHUB_REF_NAME" => name, **env))
end
