# frozen_string_literal: true

class UvScript
  def initialize(folder, status: 0, said: "")
    # Stands in for uv: it keeps the token of its environment and its words,
    # and answers as a test says.
    @folder = folder
    write("uv", "#!/bin/sh\nprintf '%s\\n' \"$UV_PUBLISH_TOKEN $*\" >> #{path('asked')}\n" \
                "cat #{path('said')} >&2\nexit #{status}\n")
    # Windows runs no file without an extension, and would find the real uv,
    # which mise.toml pins, further along the search path.
    write("uv.cmd", "@sh \"%~dp0uv\" %*\r\n")
    write("asked", "")
    write("said", said)
  end

  def search_path = [@folder, ENV.fetch("PATH")].join(File::PATH_SEPARATOR)

  def asked = File.read(path("asked")).lines(chomp: true)

  private

  def path(name) = File.join(@folder, name)

  def write(name, text) = File.write(path(name), text, perm: 0o755)
end
