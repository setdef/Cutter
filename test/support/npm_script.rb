# frozen_string_literal: true

class NpmScript
  def initialize(folder, status: 0, out: "{}", err: "")
    # Stands in for the npm program: it keeps the ID-token request token of its
    # environment, its words, and how long it may wait, and answers as a test
    # says.
    @folder = folder
    write("npm", "#!/bin/sh\nprintf '%s\\n' \"$ACTIONS_ID_TOKEN_REQUEST_TOKEN\" \"$@\" > #{path('asked')}\n" \
                 "printf '%s' \"$NPM_CONFIG_FETCH_TIMEOUT\" > #{path('wait')}\n" \
                 "cat #{path('out')}\ncat #{path('err')} >&2\nexit #{status}\n")
    # Windows runs no file without an extension, and npm there is this one.
    write("npm.cmd", "@sh \"%~dp0npm\" %*\r\n")
    write("asked", "")
    write("out", out)
    write("err", err)
  end

  def search_path = [@folder, ENV.fetch("PATH")].join(File::PATH_SEPARATOR)

  def asked = File.read(path("asked")).lines(chomp: true)

  def wait = File.read(path("wait"))

  private

  def path(name) = File.join(@folder, name)

  def write(name, text) = File.write(path(name), text, perm: 0o755)
end
