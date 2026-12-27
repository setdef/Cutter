# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/scoop/validator"

class ScoopValidatorTest < Minitest::Test
  FAULT = <<-TEXT.chomp
      [*] Error: Required properties are missing from object: license.
        [^] Line: /tmp/a1/invoice.json:%d:%d
        [^] Path: http://scoop.sh/draft/schema#/Required
  TEXT
  UNREAD = "    [*] invoice.json: Unexpected end of content. Path 'version', line 2, position 0."

  def test_says_each_fault_with_its_line_and_without_the_manifests_path
    said = [format(FAULT, 1, 1), format(FAULT, 1, 9), UNREAD, "another kind"]

    assert_equal ["Required properties are missing from object: license, on line 1",
                  "invoice.json: Unexpected end of content. Path 'version', line 2, position 0.", "another kind"],
                 Cutter::Scoop::ValidatorOutput.new(JSON.generate(said), true).faults
  end

  def test_passes_no_manifest_when_the_check_says_nothing_it_can_read
    [["[]", false], ["", true], ["{}", true], ["[1]", true]].each do |out, passed|
      assert_raises(Cutter::Unpublishable) { Cutter::Scoop::ValidatorOutput.new(out, passed).faults }
    end
  end

  def test_runs_pwsh_with_the_script
    assert_match(/-NoProfile -NonInteractive -File \S+check\.ps1 scoop-folder invoice\.json$/, said)
  end

  def test_gives_pwsh_none_of_the_jobs_variables
    refute_includes said, "SECRET"
  end

  private

  def said
    Dir.mktmpdir do |folder|
      log = StringIO.new

      assert_empty faults_of(folder, log)
      log.string
    end
  end

  def faults_of(folder, log)
    program = File.join(folder, "pwsh")
    File.write(program, "#!/bin/sh\necho \"$@\" >&2\nenv >&2\necho '[]'\n", perm: 0o755)
    ENV["CUTTER_SECRET"] = "SECRET"
    Cutter::Scoop::Validator.with(program, "scoop-folder", log) { it.faults("invoice.json") }
  ensure
    ENV.delete("CUTTER_SECRET")
  end
end
