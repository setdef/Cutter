# frozen_string_literal: true

require "stringio"
require "tmpdir"
require "cutter/recipes_account/reading"
require "support/fake_gh"
require "support/github_stand_in"

class ReadingTestCase < Minitest::Test
  def initialize(name)
    super
    # A GitHub, and a gh that is logged in to it.
    @github = GitHubStandIn.new
    @fake = FakeGh.new(Dir.mktmpdir)
    @log = StringIO.new
  end

  def setup = fake.reach(github.start.url)

  def teardown
    github.stop
    FileUtils.rm_r(File.dirname(fake.program))
  end

  private

  attr_reader :github, :fake, :log

  def reading(program = fake.program)
    Cutter::RecipesAccount::Reading.of(Cutter::RecipesAccount::Gh.new(log, program:), github.url, log)
  end
end
