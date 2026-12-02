# frozen_string_literal: true

require "json"
require "openssl"

module AppKey
  # A GitHub App's private key, made for the tests' process alone, as GitHub
  # gives one: an RSA key in PEM form.
  KEY = OpenSSL::PKey::RSA.generate(2048)
  PEM = KEY.to_pem.freeze

  def self.decoded(token)
    # The header and the claims, and whether KEY signed them.
    signed, signature = token.unpack("a#{token.rindex('.')}xa*")
    parts = signed.split(".").map { decode(it) }.map { JSON.parse(it) }
    [*parts, KEY.public_key.verify("SHA256", decode(signature), signed)]
  end

  def self.decode(part) = part.tr("-_", "+/").unpack1("m")
end
