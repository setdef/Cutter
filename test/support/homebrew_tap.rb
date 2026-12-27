# frozen_string_literal: true

require "support/bare_trunk"

class HomebrewTap < BareTrunk
  # The program in place of Homebrew's keeps its variables and what it is
  # asked.
  LOG = "asked"

  def self.open(name, files)
    Dir.mktmpdir do |root|
      File.write(File.join(root, LOG), "")
      yield new(root, name).tap { it.push(files) }
    end
  end

  def variables
    { "GITHUB_SERVER_URL" => server_url, "GITHUB_REPOSITORY_OWNER" => "acme", "CUTTER_TAP" => "",
      "CUTTER_ARTIFACT" => "", "CUTTER_ARTIFACT_PATH" => File.join(root, "built"),
      "CUTTER_TAPS" => File.join(root, "taps"), "CUTTER_BREW" => brew }
  end

  def asked = File.read(log_of_brew)

  private

  def log_of_brew = File.join(root, LOG)

  def brew = program("brew", "")

  def program(name, more)
    path = File.join(root, name)
    File.write(path, "#!/bin/sh\n{ env; echo \"$@\"; } >> '#{log_of_brew}'\n#{more}", perm: 0o755)
    path
  end
end
