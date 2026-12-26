# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/arguments"

class CommandLineArgumentsTest < Minitest::Test
  def test_reads_a_words_bytes_as_utf8_where_the_locale_is_ascii
    arguments = Cutter::CommandLine::Arguments.new(Encoding::US_ASCII)

    assert_equal ["é"], arguments.read(["é".b])
  end

  def test_converts_a_word_from_the_locales_encoding
    arguments = Cutter::CommandLine::Arguments.new(Encoding::Windows_1252)

    assert_equal ["é"], arguments.read(["é".encode(Encoding::Windows_1252)])
  end
end
