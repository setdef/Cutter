# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/npm_account/shell"

class NpmAccountBatchFileTest < Minitest::Test
  # A home that is asked for only by an npm that runs.
  Home = Data.define do
    def variables = raise("npm ran")
  end
  RUN = lambda do |word, windows|
    Cutter::NpmAccount::Shell.new("https://npm", Home.new, StringIO.new, windows:).run(["trust", word])
  end

  def test_gives_a_batch_file_no_word_that_could_start_a_command
    ['a"&calc', "%PATH%", "a^b", "a\nb"].each do |word|
      error = assert_raises(Cutter::CommandLine::Refusal) { RUN.call(word, true) }

      assert_includes error.message, "can't give npm #{word.inspect} on Windows"
    end
  end

  def test_gives_every_other_word_and_on_other_systems_each
    [["my registries", true], ["a&b", true], ['a"&calc', false]].each do |word, windows|
      assert_equal "npm ran", assert_raises(RuntimeError) { RUN.call(word, windows) }.message
    end
  end
end
