# frozen_string_literal: true

require "test_helper"
require "stringio"
require "timeout"
require "tmpdir"
require "cutter/recipes_account/gh"

class RecipesGhTest < Minitest::Test
  RUBY = ["--disable-gems", "-e"].freeze

  def initialize(name)
    super
    @log = StringIO.new
  end

  def test_gives_gh_its_input_and_variables_and_writes_neither_in_the_log
    said = answer('print [$stdin.read, ENV.fetch("GH_HOST")]', "private half")

    assert_equal ["private half", "github.com"], said.json
    refute_includes @log.string, "private half"
  end

  def test_ends_a_gh_that_takes_too_long
    assert_equal "gh didn't answer within 0.2 seconds, so cutter ended it; run this again",
                 problem(answer("sleep", "", limit: 0.2))
  end

  def test_waits_no_longer_for_what_a_wrapper_around_gh_started
    said = Timeout.timeout(10) do
      answer('spawn(Gem.ruby, "--disable-gems", "-e", "sleep 20"); sleep 20', "", limit: 0.2)
    end

    refute_predicate said, :done?
  end

  def test_says_that_it_may_not_run_the_gh_it_found
    Dir.mktmpdir do |folder|
      hub = Cutter::RecipesAccount::Gh.new(@log, program: folder)

      assert_match(/\Acan't run gh: /, assert_raises(Cutter::CommandLine::Refusal) { hub.run(["x"]) }.message)
    end
  end

  def test_goes_on_when_gh_ends_without_reading
    assert_equal "no; again", problem(answer('warn "no\n\nagain"; exit 1', "x" * 1_000_000))
  end

  def test_refuses_an_answer_that_is_no_json
    assert_equal "gh gave an answer that is no JSON", problem(answer("print 1, 2, :a"))
  end

  def test_says_where_to_get_gh
    hub = Cutter::RecipesAccount::Gh.new(@log, program: "/nowhere/gh")

    assert_match(/\Afound no gh; .* https/, assert_raises(Cutter::CommandLine::Refusal) { hub.run(["x"]) }.message)
  end

  private

  def answer(script, input = "", limit: 60)
    Cutter::RecipesAccount::Gh.new(@log, program: Gem.ruby, limit:).run([*RUBY, script], input)
  end

  def problem(said) = (@problem ||= assert_raises(Cutter::Unpublishable) { said.json }.message)
end
