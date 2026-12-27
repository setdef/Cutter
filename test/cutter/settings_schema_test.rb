# frozen_string_literal: true

require "test_helper"
require "json"
require "json_schemer"
require "cutter/settings_check"
require "cutter/settings_yaml"
require "support/settings_documents"

class SettingsSchemaTest < Minitest::Test
  SCHEMA = JSON.parse(File.read(File.expand_path("../../schema/cutter.schema.json", __dir__)))

  def initialize(name)
    super
    # The schema reads `pattern` as ECMA-262 does, as JSON Schema says, so
    # that `^` and `$` match only at the ends of the value, as `\A` and `\z`
    # do in Ruby. json_schemer reads it as Ruby does unless told.
    @schema = JSONSchemer.schema(SCHEMA, regexp_resolver: "ecma")
    @yaml = nil
  end

  def test_declares_the_draft_it_follows_and_follows_it
    assert_equal ["https://json-schema.org/draft/2020-12/schema", true],
                 [SCHEMA.fetch("$schema"), JSONSchemer.valid_schema?(SCHEMA)]
  end

  def test_agrees_with_cutters_check_on_each_usable_file
    SettingsDocuments::USABLE.each { assert_equal [true, true], judged(it), it }
  end

  def test_agrees_with_cutters_check_on_each_unusable_file
    SettingsDocuments::UNUSABLE.each { assert_equal [false, false], judged(it), it }
  end

  def test_leaves_a_tag_prefix_given_twice_to_cutters_check
    text = "packages:\n  - {prefix: invoice/, changelog: a.md}\n  - {prefix: invoice/, changelog: b.md}\n"

    assert_equal [true, false], judged(text)
  end

  def test_leaves_a_winget_package_given_twice_to_cutters_check
    entries = %w[a/ b/].map { "  - {prefix: #{it}, changelog: a.md, winget: {package: Acme.Invoice}}\n" }

    assert_equal [true, false], judged("winget: {account: acme-bot}\npackages:\n#{entries.join}")
  end

  def test_leaves_names_that_cant_be_branches_beside_each_other_to_cutters_check
    texts = ["trunk: stable\n", "trunk: main\nstable: main/stable\n",
             "trunk: invoice\npackages:\n  - {prefix: invoice/, changelog: a.md}\n"]

    texts.each { assert_equal [true, false], judged(it), it }
  end

  private

  def judged(text)
    @yaml = Cutter::SettingsYaml.new(text)

    assert_nil @yaml.problem, text
    [@schema.valid?(document), !Cutter::SettingsCheck.problem(document)]
  end

  def document = @yaml.document
end
