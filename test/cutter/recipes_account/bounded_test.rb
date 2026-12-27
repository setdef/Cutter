# frozen_string_literal: true

require "test_helper"
require "open3"
require "cutter/recipes_account/bounded"

class RecipesBoundedTest < Minitest::Test
  RUBY = [Gem.ruby, "--disable-gems", "-e"].freeze

  # A program that runs past its limit, and exits with status 0 once killed, as
  # every process that Ruby kills does on Windows.
  Late = Data.define(:pid, :value) do
    def join(_seconds) = nil

    def alive? = true
  end

  def test_takes_a_program_that_it_ended_for_a_failure_whatever_its_status
    pid = spawn(*RUBY, "sleep")
    _out, success = Open3.capture2(*RUBY, "")

    refute_predicate Cutter::RecipesAccount::Bounded.new(Late.new(pid, success), 0), :succeeded?
  ensure
    Process.wait(pid)
  end
end
