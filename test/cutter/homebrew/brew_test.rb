# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/homebrew/brew"

class HomebrewBrewTest < Minitest::Test
  # A program in place of Homebrew's, which writes the names of its variables.
  WORDS = ["--disable-gems", "-e", 'puts ENV.keys, File.directory?(ENV.fetch("HOME")); exit 3'].freeze

  def initialize(name)
    super
    @log = StringIO.new
    @out, @passed = Cutter::Homebrew::Brew.with(Gem.ruby, @log) { it.run(*WORDS) }
  end

  def test_gives_what_homebrew_writes_and_whether_it_succeeded
    assert_equal ["true", false], [@out.lines(chomp: true).last, @passed]
  end

  def test_gives_homebrew_a_home_folder_and_none_of_the_jobs_variables
    assert_empty @out.lines(chomp: true).grep(/BUNDLE|RUBY|GEM/)
    assert_includes @out, "HOME\n"
  end

  def test_shows_the_command_and_what_homebrew_writes_in_the_log
    assert_equal "Cutter: brew #{WORDS.join(' ')}\n#{@out}", @log.string
  end
end
