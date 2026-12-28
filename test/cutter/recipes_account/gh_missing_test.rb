# frozen_string_literal: true

require "test_helper"
require "stringio"
require "timeout"
require "tmpdir"
require "cutter/recipes_account/gh"

class RecipesGhMissingTest < Minitest::Test
  def initialize(name)
    super
    @log = StringIO.new
  end

  def test_says_that_it_may_not_run_the_gh_it_found
    Dir.mktmpdir do |folder|
      hub = Cutter::RecipesAccount::Gh.new(@log, program: folder)

      assert_match(/\Acan't run gh: /, assert_raises(Cutter::CommandLine::Refusal) { hub.run(["x"]) }.message)
    end
  end

  def test_says_where_to_get_gh
    hub = Cutter::RecipesAccount::Gh.new(@log, program: "/nowhere/gh")

    assert_match(/\Afound no gh; .* https/, assert_raises(Cutter::CommandLine::Refusal) { hub.run(["x"]) }.message)
  end
end
