# frozen_string_literal: true

require "test_helper"
require "cutter/settings_yaml"

class SettingsYamlRefusalsTest < Minitest::Test
  REFUSES = "Psych, Ruby's YAML reader, refuses it: "
  PROBLEM = ->(text) { Cutter::SettingsYaml.new(text).problem }

  def test_refuses_an_alias_in_psychs_words
    assert_equal "#{REFUSES}Alias parsing was not enabled. To enable it, pass `aliases: true` to `Psych::load` or " \
                 "`Psych::safe_load`.",
                 PROBLEM.call("title: &t A\nlabel: *t\n")
  end

  def test_refuses_a_class_psych_doesnt_permit_in_psychs_words
    assert_equal ["#{REFUSES}Tried to load unspecified class: Date",
                  "#{REFUSES}Tried to load unspecified class: Symbol"],
                 [PROBLEM.call("end-of-life: 2027-06-30\n"), PROBLEM.call("title: :invoice\n")]
  end

  def test_refuses_what_psych_fails_to_read_in_psychs_words
    assert_equal "#{REFUSES}invalid value for Float(): \"secret\"", PROBLEM.call("title: !!float secret\n")
  end

  def test_refuses_nesting_too_deep_for_psych_or_libyaml
    # libyaml 0.2.7 stops at 1,000 levels of nesting, before Psych runs out of
    # stack. libyaml 0.2.5 has no limit.
    refusals = ["#{REFUSES}stack level too deep",
                "it is not YAML: exceeded maximum nesting depth while increasing flow level at line 1 column 1001"]

    assert_includes refusals, PROBLEM.call("#{'[' * 30_000}#{']' * 30_000}\n")
  end
end
