# frozen_string_literal: true

require "stringio"
require "test_helper"
require "support/cutter_test_case"
require "cutter/command_line/program"

# clig.dev: in help text, link to the web version of the documentation.
class CommandLineCommandLinksTest < CutterTestCase
  REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/cli.md"

  def test_links_the_web_reference_in_its_full_help
    assert_includes cutter("help")[1], "Documentation:\n  #{REFERENCE}\n"
  end

  def test_links_the_section_of_a_command_in_its_help
    assert_includes cutter("help", "boom")[1], "Documentation:\n  #{REFERENCE}#cutter-boom\n"
  end

  def test_links_the_section_of_each_command_that_the_reference_has
    %w[lint init help].each do |name|
      out = StringIO.new
      Cutter::CommandLine::Program.new({}, out, StringIO.new, StringIO.new).run(["help", name])

      assert_includes out.string, "Documentation:\n  #{REFERENCE}#cutter-#{name}\n", name
    end
  end

  def test_links_only_sections_that_the_reference_has
    reference = File.read(File.expand_path("../../../docs/reference/cli.md", __dir__))

    sections = %w[help init lint].select { reference.include?("\n## `cutter #{it}`\n") }

    assert_equal %w[help init lint], sections
  end
end
