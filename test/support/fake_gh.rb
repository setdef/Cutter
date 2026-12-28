# frozen_string_literal: true

class FakeGh
  # It keeps each command and what came in on standard input, and answers as a
  # test says, by the command.
  SCRIPT = <<~SH
    #!/bin/sh
    cd "$(dirname "$0")" || exit 2
    key=$(printf '%s' "$*" | tr -c 'A-Za-z0-9' '_')
    printf '%s\\n' "$*" >> asked
    cat > "in_$key"
    if [ -f "fail_$key" ]; then cat "fail_$key" >&2; exit 1; fi
    if [ -f "refused_$key" ] && grep -qF -f "refused_$key" "in_$key"; then exit 1; fi
    if [ -f "out_$key" ]; then cat "out_$key"; fi
  SH
  # A key that GitHub has made of what cutter sent.
  ADDED = '{"id":7}'

  def self.key(command) = command.gsub(/[^A-Za-z0-9]/, "_")

  def initialize(folder, windows: Gem.win_platform?)
    @folder = folder
    @windows = windows
    write("gh", SCRIPT)
    # Windows runs no file without an extension.
    write("gh.cmd", "@sh \"%~dp0gh\" %*\r\n")
    write("asked", "")
    say("api --method POST repos/acme/homebrew-tap/keys --input -", ADDED)
    fail("api --method GET orgs/acme", "gh: Not Found (HTTP 404)")
  end

  def program = File.join(@folder, @windows ? "gh.cmd" : "gh")

  def say(command, text) = write("out_#{FakeGh.key(command)}", text)

  def fail(command, text) = write("fail_#{FakeGh.key(command)}", text)

  def refuse(command, input) = write("refused_#{FakeGh.key(command)}", "#{input}\n")

  def answer_for(owner, text)
    command = "api --method GET orgs/#{owner}"
    File.delete(File.join(@folder, "fail_#{FakeGh.key(command)}"))
    say(command, text)
  end

  def asked = File.read(File.join(@folder, "asked")).lines(chomp: true)

  def given(command) = File.read(File.join(@folder, "in_#{FakeGh.key(command)}"))

  private

  def write(name, text) = File.write(File.join(@folder, name), text, perm: 0o755)
end
