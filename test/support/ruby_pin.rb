# frozen_string_literal: true

# A platform's line in mise.toml, as exe/install-ruby reads it.
RubyPin = Data.define(:url, :digest) do
  def to_s = "platforms.linux-x64 = { url = \"#{url}\", checksum = \"sha256:#{digest}\" }\n"
end
