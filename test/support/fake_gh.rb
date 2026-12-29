# frozen_string_literal: true

require "fileutils"

class FakeGh
  # What GitHub gets of its login.
  LOGIN = "token gho_0a1b"
  STATUS = "auth status --hostname github.com"

  # It keeps each command and what came in on standard input, and answers as a
  # test says, by the command.
  SCRIPT = <<~SH
    #!/bin/sh
    cd "$(dirname "$0")" || exit 2
    key=$(printf '%s' "$*" | tr -c 'A-Za-z0-9' '_')
    printf '%s\\n' "$*" >> asked
    cat > "in_$key"
    if [ "$1 $2" = "run download" ]; then
      if [ ! -d artifact ]; then echo "no valid artifacts found to download" >&2; exit 1; fi
      for last; do :; done
      cp -R artifact "$last"; exit
    fi
    if [ -f "fail_$key" ]; then cat "fail_$key" >&2; exit 1; fi
    if [ -f "refused_$key" ] && grep -qF -f "refused_$key" "in_$key"; then exit 1; fi
    if [ -f "out_$key" ]; then cat "out_$key"; exit; fi
    if [ ! -f github ]; then exit; fi
    for path; do :; done
    case "$1 $2 $3 $path" in
      "api --method GET "*/environments*|"api --method GET "*/branches*) exit ;;
      "api --method GET "*) url=$(cat github)/$path ;;
      "api --header "*) url=$path ;;
      *) exit ;;
    esac
    status=$(curl -s -H "Authorization: $(cat login)" -o "body_$$" -w '%''{http_code}' "$url")
    if [ "$status" -ge 400 ]; then echo "gh: Refused (HTTP $status)" >&2; exit 1; fi
    cat "body_$$"
  SH

  def self.key(command) = command.gsub(/[^A-Za-z0-9]/, "_")

  def initialize(folder, windows: Gem.win_platform?)
    @folder = folder
    @windows = windows
    write("gh", SCRIPT)
    # Windows runs no file without an extension.
    write("gh.cmd", "@sh \"%~dp0gh\" %*\r\n")
    write("asked", "")
    write("login", LOGIN)
  end

  def program = File.join(@folder, @windows ? "gh.cmd" : "gh")

  def reach(url)
    # What no test gave an answer for, it asks of the GitHub at `url`.
    write("github", url)
    self
  end

  def log_out = fail(STATUS, "You are not logged into any accounts on github.com")

  def say(command, text) = write("out_#{FakeGh.key(command)}", text)

  def fail(command, text) = write("fail_#{FakeGh.key(command)}", text)

  def keep(files)
    # The files of the one artifact that `gh run download` gets.
    files.each do |path, bytes|
      place = File.join(@folder, "artifact", path)
      FileUtils.mkdir_p(File.dirname(place))
      File.binwrite(place, bytes)
    end
  end

  def refuse(command, input) = write("refused_#{FakeGh.key(command)}", "#{input}\n")

  def asked = File.read(File.join(@folder, "asked")).lines(chomp: true)

  def changes
    # What it was asked but to read, or whether it has a login.
    asked.grep_v(/\Aapi --method GET |\A#{STATUS}\z/o)
  end

  def given(command) = File.read(File.join(@folder, "in_#{FakeGh.key(command)}"))

  private

  def write(name, text) = File.write(File.join(@folder, name), text, perm: 0o755)
end
