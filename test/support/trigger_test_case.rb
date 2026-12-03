# frozen_string_literal: true

require "cutter/packages"
require "cutter/trigger"

class TriggerTestCase < Minitest::Test
  PACKAGES = "invoice/ gems/invoice/CHANGELOG.md\ngems/receipt/ gems/receipt/CHANGELOG.md\n"

  def initialize(name)
    super
    @env = { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF_TYPE" => "branch" }
  end

  private

  def unpreviewed(branches, packages = "")
    branches.zip(notices(branches, packages)).select { |_, notice| notice }.map(&:first)
  end

  def notices(branches, packages = "")
    branches.map { |branch| trigger(branch, {}, packages).notice }
  end

  def trigger(name, env = {}, packages = "")
    Cutter::Trigger.new(@env.merge("GITHUB_REF_NAME" => name, **env), Cutter::Packages.read(packages, "CHANGELOG.md"))
  end
end
