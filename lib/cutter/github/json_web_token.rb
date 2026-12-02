# frozen_string_literal: true

require "json"
require "openssl"

module Cutter
  module GitHub
    class JSONWebToken
      HEADER = { alg: "RS256", typ: "JWT" }.freeze
      # GitHub asks for an issue time 60 seconds back, against clock drift.
      DRIFT = 60
      # Long enough for the two requests that mint an App's token, each within
      # Connection::TIMEOUTS, and well inside the 10 minutes GitHub allows.
      LIFETIME = 300

      def self.encode(bytes) = [bytes].pack("m0").tr("+/", "-_").delete("=")

      def initialize(issuer, key, now)
        @issuer = issuer
        @key = key
        @now = now.to_i
      end

      def signed
        data = [HEADER, claims].map { JSONWebToken.encode(JSON.generate(it)) }.join(".")
        "#{data}.#{JSONWebToken.encode(@key.sign(OpenSSL::Digest.new('SHA256'), data))}"
      end

      private

      def claims = { iat: @now - DRIFT, exp: @now + LIFETIME, iss: @issuer }
    end
  end
end
