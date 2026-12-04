# frozen_string_literal: true

require "test_helper"
require "cutter/core_schema"

class CoreSchemaTest < Minitest::Test
  PLAIN = Cutter::CoreSchema.method(:plain)

  def test_reads_null
    assert_equal [nil] * 5, ["null", "Null", "NULL", "~", ""].map(&PLAIN)
  end

  def test_reads_booleans_in_three_spellings
    assert_equal [true, true, true, false, false, false], %w[true True TRUE false False FALSE].map(&PLAIN)
  end

  def test_reads_decimal_octal_and_hexadecimal_integers
    assert_equal([[42, Integer], [-7, Integer], [3, Integer], [17, Integer], [15, Integer], [255, Integer]],
                 %w[42 -7 +3 017 0o17 0xfF].map(&PLAIN).map { [it, it.class] })
  end

  def test_reads_floats
    assert_equal [1500.0, 0.25, 3.0, -0.5, 1000.0, -20.0], %w[1.5e3 .25 3. -.5 +1e3 -2E+01].map(&PLAIN)
  end

  def test_reads_infinity_and_not_a_number
    assert_equal [Float::INFINITY, -Float::INFINITY, Float::INFINITY, true, true],
                 [*%w[.inf -.Inf +.INF].map(&PLAIN), *%w[.nan .NAN].map(&PLAIN).map(&:nan?)]
  end

  def test_reads_as_a_string_what_yaml_1_1_read_otherwise
    texts = %w[yes No on OFF y n tRue nUll 1:30 0b101 1_000 0O17 0X1A 2026-12-03 :invoice = nan inf .Nan]

    assert_equal texts, texts.map(&PLAIN)
  end
end
