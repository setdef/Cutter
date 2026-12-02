# frozen_string_literal: true

require "openssl"
require_relative "../concealed"
require_relative "error"
require_relative "json_web_token"

module Cutter
  module GitHub
    class App
      include Concealed

      def initialize(id, pem, clock, reader:)
        @id = id
        @reader = reader
        @pem = pem
        @clock = clock
      end

      def given? = !@id.empty?

      def problem
        keyless = @pem.empty?
        return if !given? && keyless
        return "the app-id input is set, but #{@reader} got no app-private-key secret" if keyless
        return "#{@reader} got an app-private-key secret, but the app-id input is empty" unless given?

        "the app-private-key secret is no RSA private key in PEM form" unless key
      end

      def signed = JSONWebToken.new(@id, key || raise(Error, problem.to_s), @clock.now).signed

      private

      def key
        # An empty passphrase keeps OpenSSL from asking for one on a terminal.
        OpenSSL::PKey::RSA.new(@pem, "").then { it if it.private? }
      rescue OpenSSL::PKey::PKeyError
        nil
      end
    end
  end
end
