# frozen_string_literal: true

require "test_helper"
require "cutter/version_line"

class VersionLineWriteTest < Minitest::Test
  GEM = Cutter::VersionLine.new(before: 'VERSION = "', after: '"')
  CARGO = Cutter::VersionLine.new(below: "[package]", before: 'version = "', after: '"')

  def test_writes_the_version_and_leaves_every_other_byte_as_it_was
    text = %(# é\r\n  VERSION = "0.3.2"\r\nVERSION = "0.3.2")

    assert_equal %(# é\r\n  VERSION = "0.4.0"\r\nVERSION = "0.3.2").b, GEM.written(text, "0.4.0").b
  end

  def test_writes_bytes_that_are_no_utf_eight_as_they_were
    stray = 255.chr

    assert_equal "#{stray}\nVERSION = \"0.4.0\"\n", GEM.written("#{stray}\nVERSION = \"0.3.2\"\n", "0.4.0")
  end

  def test_writes_only_below_the_text_below
    manifest = %([dependencies]\nversion = "1.0.0"\n\n[package]\nversion = "0.3.2"\n)

    assert_equal manifest.sub('"0.3.2"', '"0.4.0"'), CARGO.written(manifest, "0.4.0")
  end

  def test_writes_a_version_alone_on_its_line
    assert_equal "0.5.0\n", Cutter::VersionLine.new(before: "", after: "").written("0.4.0\n", "0.5.0")
  end

  def test_leaves_a_text_without_a_line_as_it_is
    assert_equal "module Invoice\nend\n", GEM.written("module Invoice\nend\n", "0.4.0")
  end
end
