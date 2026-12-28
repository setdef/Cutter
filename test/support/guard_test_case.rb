# frozen_string_literal: true

require "json"
require "stringio"
require "tmpdir"
require "cutter/recipes_account/gh"
require "cutter/recipes_account/guard"
require "support/environment_requests"
require "support/fake_gh"

class GuardTestCase < Minitest::Test
  include EnvironmentRequests

  RULES = [{ name: "trunk", type: "branch" }, { name: "release/*", type: "branch" }, { name: "v*", type: "tag" }].freeze
  OWN = { "protected_branches" => false, "custom_branch_policies" => true }.freeze

  def initialize(name)
    super
    @folder = Dir.mktmpdir
    @hub = FakeGh.new(@folder)
  end

  def teardown = FileUtils.rm_r(@folder)

  private

  attr_reader :hub

  def guard = @guard ||= Cutter::RecipesAccount::Guard.new(gh, "acme/invoice", "npm")

  def gh = Cutter::RecipesAccount::Gh.new(StringIO.new, program: hub.program)

  def problem = guard.task(RULES).run

  def there(**environment) = hub.say(STATE, JSON.generate({ deployment_branch_policy: nil, **environment }))

  def sent(command) = JSON.parse(hub.given(command))

  def changes = hub.asked.grep(/PUT|POST|DELETE/)

  def stored?
    guard.admit
    true
  rescue Cutter::Unpublishable
    false
  end
end
